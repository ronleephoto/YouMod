#import "SponsorBlock.h"
#import "Headers.h"

@implementation SBSegment
@end

@interface SponsorBlockManager ()
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSArray<SBSegment *> *> *cache;
@property (nonatomic, strong) NSMutableSet<NSString *> *pendingRequests;
@end

@implementation SponsorBlockManager

+ (instancetype)sharedManager {
    static SponsorBlockManager *manager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[self alloc] init];
    });
    return manager;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _cache = [NSMutableDictionary dictionary];
        _pendingRequests = [NSMutableSet set];
    }
    return self;
}

- (NSArray<NSString *> *)enabledCategories {
    NSMutableArray<NSString *> *categories = [NSMutableArray array];
    if (IS_ENABLED(SBSkipSponsors)) [categories addObject:@"sponsor"];
    if (IS_ENABLED(SBSkipIntros)) [categories addObject:@"intro"];
    if (IS_ENABLED(SBSkipOutros)) [categories addObject:@"outro"];
    if (IS_ENABLED(SBSkipInteraction)) [categories addObject:@"interaction"];
    if (IS_ENABLED(SBSkipSelfPromo)) [categories addObject:@"selfpromo"];
    if (IS_ENABLED(SBSkipNonMusic)) [categories addObject:@"music_offtopic"];
    return categories.copy;
}

- (void)fetchSegmentsForVideoID:(NSString *)videoID completion:(void(^)(NSArray<SBSegment *> *segments))completion {
    if (!IS_ENABLED(SponsorBlockEnabled) || !videoID.length) {
        if (completion) completion(@[]);
        return;
    }

    @synchronized (self) {
        if (self.cache[videoID]) {
            if (completion) completion(self.cache[videoID]);
            return;
        }
        if ([self.pendingRequests containsObject:videoID]) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 500 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
                [self fetchSegmentsForVideoID:videoID completion:completion];
            });
            return;
        }
        [self.pendingRequests addObject:videoID];
    }

    NSArray<NSString *> *categories = [self enabledCategories];
    if (!categories.count) {
        @synchronized (self) {
            [self.pendingRequests removeObject:videoID];
        }
        if (completion) completion(@[]);
        return;
    }

    NSMutableString *categoryParams = [NSMutableString string];
    for (NSString *category in categories) {
        [categoryParams appendFormat:@"&category=%@", category];
    }

    NSString *urlString = [NSString stringWithFormat:@"https://sponsor.ajay.app/api/skipSegments?videoID=%@%@", videoID, categoryParams];
    NSURL *url = [NSURL URLWithString:urlString];
    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithURL:url completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        NSMutableArray<SBSegment *> *segments = [NSMutableArray array];

        if (data && !error) {
            NSArray *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
            if ([json isKindOfClass:[NSArray class]]) {
                for (NSDictionary *obj in json) {
                    NSArray *segmentValues = obj[@"segment"];
                    NSString *category = obj[@"category"];
                    if (![segmentValues isKindOfClass:[NSArray class]] || segmentValues.count != 2) continue;
                    SBSegment *segment = [[SBSegment alloc] init];
                    segment.start = [segmentValues[0] doubleValue];
                    segment.end = [segmentValues[1] doubleValue];
                    segment.skipped = NO;
                    segment.category = [self categoryFromString:category];
                    [segments addObject:segment];
                }
            }
        }

        @synchronized (self) {
            self.cache[videoID] = segments.copy;
            [self.pendingRequests removeObject:videoID];
        }

        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) completion(self.cache[videoID] ?: @[]);
        });
    }];
    [task resume];
}

- (SBSegment *)segmentToSkipAtTime:(NSTimeInterval)time forVideoID:(NSString *)videoID {
    NSArray<SBSegment *> *segments = nil;
    @synchronized (self) {
        segments = self.cache[videoID];
    }
    if (!segments) return nil;

    for (SBSegment *segment in segments) {
        if (time >= segment.start && time < (segment.end - 0.5) && !segment.skipped) {
            return segment;
        }
        if (time < segment.start) {
            segment.skipped = NO;
        }
    }
    return nil;
}

- (void)clearCacheForVideoID:(NSString *)videoID {
    @synchronized (self) {
        [self.cache removeObjectForKey:videoID];
    }
}

- (SBCategory)categoryFromString:(NSString *)category {
    if ([category isEqualToString:@"sponsor"]) return SBCategorySponsor;
    if ([category isEqualToString:@"intro"]) return SBCategoryIntro;
    if ([category isEqualToString:@"outro"]) return SBCategoryOutro;
    if ([category isEqualToString:@"interaction"]) return SBCategoryInteraction;
    if ([category isEqualToString:@"selfpromo"]) return SBCategorySelfPromo;
    if ([category isEqualToString:@"music_offtopic"]) return SBCategoryNonMusic;
    return SBCategorySponsor;
}

- (NSString *)displayNameForCategory:(SBCategory)category {
    switch (category) {
        case SBCategorySponsor: return @"Sponsor";
        case SBCategoryIntro: return @"Intro";
        case SBCategoryOutro: return @"Outro";
        case SBCategoryInteraction: return @"Interaction Reminder";
        case SBCategorySelfPromo: return @"Self-Promotion";
        case SBCategoryNonMusic: return @"Non-Music";
    }
}

@end
