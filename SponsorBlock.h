#import <Foundation/Foundation.h>

typedef NS_ENUM(NSInteger, SBCategory) {
    SBCategorySponsor = 0,
    SBCategoryIntro = 1,
    SBCategoryOutro = 2,
    SBCategoryInteraction = 3,
    SBCategorySelfPromo = 4,
    SBCategoryNonMusic = 5,
};

@interface SBSegment : NSObject
@property (nonatomic, assign) NSTimeInterval start;
@property (nonatomic, assign) NSTimeInterval end;
@property (nonatomic, assign) SBCategory category;
@property (nonatomic, assign) BOOL skipped;
@end

@interface SponsorBlockManager : NSObject
+ (instancetype)sharedManager;
- (void)fetchSegmentsForVideoID:(NSString *)videoID completion:(void(^)(NSArray<SBSegment *> *segments))completion;
- (SBSegment *)segmentToSkipAtTime:(NSTimeInterval)time forVideoID:(NSString *)videoID;
- (void)clearCacheForVideoID:(NSString *)videoID;
- (NSString *)displayNameForCategory:(SBCategory)category;
@end
