#import "Headers.h"
#import <objc/message.h>

static NSString *YouModAdIdentifier(NSString *description) {
    for (NSString *needle in @[
        @"brand_promo",
        @"carousel_footered_layout",
        @"carousel_headered_layout",
        @"eml.expandable_metadata",
        @"feed_ad_metadata",
        @"full_width_portrait_image_layout",
        @"full_width_square_image_layout",
        @"landscape_image_wide_button_layout",
        @"post_shelf",
        @"product_carousel",
        @"product_engagement_panel",
        @"product_item",
        @"shopping_carousel",
        @"shopping_item_card_list",
        @"square_image_layout",
        @"statement_banner",
        @"text_image_button_layout",
        @"text_search_ad",
        @"video_display_full_buttoned_layout",
        @"video_display_full_layout"
    ]) {
        if ([description containsString:needle]) return needle;
    }
    return nil;
}

static BOOL YouModElementLooksLikeAd(id elementRenderer) {
    if (!elementRenderer) return NO;
    @try {
        id compat = [elementRenderer valueForKey:@"compatibilityOptions_"];
        if (compat && [[compat valueForKey:@"hasAdLoggingData_"] boolValue]) return YES;
    } @catch (...) {}
    return YouModAdIdentifier([elementRenderer description] ?: @"") != nil;
}

static NSMutableArray *YouModFilteredSectionRenderers(NSArray *sectionRenderers) {
    if (![sectionRenderers isKindOfClass:[NSArray class]]) return nil;

    NSMutableArray *filteredSections = [sectionRenderers mutableCopy];
    NSIndexSet *sectionIndexes = [filteredSections indexesOfObjectsPassingTest:^BOOL(id sectionRenderer, NSUInteger idx, BOOL *stop) {
        @try {
            id shelfContent = [sectionRenderer valueForKey:@"content"];
            id horizontalListRenderer = [shelfContent valueForKey:@"horizontalListRenderer"];
            NSMutableArray *horizontalItems = [horizontalListRenderer valueForKey:@"itemsArray"];
            if ([horizontalItems isKindOfClass:[NSMutableArray class]]) {
                NSIndexSet *horizontalIndexes = [horizontalItems indexesOfObjectsPassingTest:^BOOL(id item, NSUInteger idx2, BOOL *stop2) {
                    return YouModElementLooksLikeAd([item valueForKey:@"elementRenderer"]);
                }];
                if (horizontalIndexes.count) [horizontalItems removeObjectsAtIndexes:horizontalIndexes];
            }
        } @catch (...) {}

        @try {
            NSMutableArray *contents = [sectionRenderer valueForKey:@"contentsArray"];
            if (![contents isKindOfClass:[NSMutableArray class]] || contents.count == 0) return NO;

            if (contents.count > 1) {
                NSIndexSet *contentIndexes = [contents indexesOfObjectsPassingTest:^BOOL(id supportedRenderer, NSUInteger idx2, BOOL *stop2) {
                    return YouModElementLooksLikeAd([supportedRenderer valueForKey:@"elementRenderer"]);
                }];
                if (contentIndexes.count) [contents removeObjectsAtIndexes:contentIndexes];
            }

            id firstObject = [contents firstObject];
            return YouModElementLooksLikeAd([firstObject valueForKey:@"elementRenderer"]);
        } @catch (...) {
            return NO;
        }
    }];

    if (sectionIndexes.count) [filteredSections removeObjectsAtIndexes:sectionIndexes];
    return filteredSections;
}

%hook YTIPlayerResponse
- (BOOL)isMonetized { return IS_ENABLED(NoAds) ? NO : %orig; }
%end

%hook YTDataUtils
+ (id)spamSignalsDictionary { return IS_ENABLED(NoAds) ? nil : %orig; }
+ (id)spamSignalsDictionaryWithoutIDFA { return IS_ENABLED(NoAds) ? nil : %orig; }
%end

%hook YTAdsInnerTubeContextDecorator
- (void)decorateContext:(id)ctx { if (!IS_ENABLED(NoAds)) %orig; }
%end

%hook YTAccountScopedAdsInnerTubeContextDecorator
- (void)decorateContext:(id)ctx { if (!IS_ENABLED(NoAds)) %orig; }
%end

%hook YTIElementRenderer
- (NSData *)elementData {
    NSString *desc = [self description];
    if (IS_ENABLED(NoAds)) {
        @try {
            id compat = [self valueForKey:@"compatibilityOptions_"];
            if (compat && [[compat valueForKey:@"hasAdLoggingData_"] boolValue]) return nil;
        } @catch (...) {}
        if (YouModAdIdentifier(desc ?: @"")) return [NSData data];
    }
    return %orig;
}
%end

%hook YTInnerTubeCollectionViewController
- (void)displaySectionsWithReloadingSectionControllerByRenderer:(id)renderer {
    if (IS_ENABLED(NoAds)) {
        @try {
            id sectionRenderers = [(id)self valueForKey:@"_sectionRenderers"];
            NSMutableArray *filtered = YouModFilteredSectionRenderers(sectionRenderers);
            if (filtered) [(id)self setValue:filtered forKey:@"_sectionRenderers"];
        } @catch (...) {}
    }
    %orig;
}

- (void)addSectionsFromArray:(id)array {
    if (IS_ENABLED(NoAds)) {
        NSMutableArray *filtered = YouModFilteredSectionRenderers(array);
        if (filtered) {
            %orig(filtered);
            return;
        }
    }
    %orig;
}
%end

%hook YTSectionListViewController
- (void)loadWithModel:(id)model {
    if (IS_ENABLED(NoAds)) {
        @try {
            NSMutableArray *arr = [model valueForKey:@"contentsArray_"];
            if ([arr isKindOfClass:[NSMutableArray class]]) {
                NSIndexSet *removeIndexes = [arr indexesOfObjectsPassingTest:^BOOL(id renderer, NSUInteger idx, BOOL *stop) {
                    @try {
                        id section = [renderer valueForKey:@"itemSectionRenderer_"];
                        if (!section) return NO;
                        id first = [[section valueForKey:@"contentsArray_"] firstObject];
                        if (!first) return NO;
                        return [[first valueForKey:@"promotedVideoRenderer_"] boolValue]
                            || [[first valueForKey:@"compactPromotedVideoRenderer_"] boolValue]
                            || [[first valueForKey:@"promotedVideoInlineMutedRenderer_"] boolValue];
                    } @catch (...) {
                        return NO;
                    }
                }];
                if (removeIndexes.count) [arr removeObjectsAtIndexes:removeIndexes];
            }
        } @catch (...) {}
    }
    %orig;
}
%end

%hook YTWatchNextResultsViewController
- (void)setVisibleSections:(NSInteger)sections {
    %orig(IS_ENABLED(HideRelatedUnderPlayer) ? 1 : sections);
}
%end

%hook YTInlinePlayerBarContainerView
- (void)setPlayerBarAlpha:(CGFloat)alpha { %orig(IS_ENABLED(PersistentProgressBar) ? 1.0 : alpha); }
- (id)quietProgressBarColor { return IS_ENABLED(RedProgressBar) ? [UIColor redColor] : %orig; }
%end

%hook YTSegmentableInlinePlayerBarView
- (void)setBufferedProgressBarColor:(id)color {
    if (IS_ENABLED(RedProgressBar)) {
        if (@available(iOS 13.0, *)) {
            color = UIColor.systemGrayColor;
        } else {
            color = [UIColor lightGrayColor];
        }
    }
    %orig(color);
}
%end

%hook YTColdConfig
- (BOOL)removeNextPaddleForSingletonVideos { return IS_ENABLED(HideNextButton) || IS_ENABLED(ReplacePrevNext) ? YES : %orig; }
- (BOOL)removePreviousPaddleForSingletonVideos { return IS_ENABLED(HidePrevButton) || IS_ENABLED(ReplacePrevNext) ? YES : %orig; }
- (BOOL)replaceNextPaddleWithFastForwardButtonForSingletonVods { return IS_ENABLED(ReplacePrevNext) ? YES : %orig; }
- (BOOL)replacePreviousPaddleWithRewindButtonForSingletonVods { return IS_ENABLED(ReplacePrevNext) ? YES : %orig; }
- (BOOL)videoZoomFreeZoomEnabledGlobalConfig { return IS_ENABLED(NoFreeZoom) ? NO : %orig; }
- (BOOL)enableHideChipsInTheCommentsHeaderOnScrollIos { return IS_ENABLED(StickSortComments) ? NO : %orig; }
- (BOOL)enableChipsInTheCommentsHeaderIos { return IS_ENABLED(HideSortComments) ? NO : %orig; }
%end

%hook YTVarispeedSwitchController
- (void)setDelegate:(id)delegate {
    if (IS_ENABLED(ExtraSpeedOptions)) {
        NSObject *controller = (NSObject *)self;
        id rawOptions = [controller valueForKey:@"_options"];
        NSMutableArray *options = rawOptions ? [rawOptions mutableCopy] : [NSMutableArray array];
        NSArray *extraOptions = @[
            @[@"2.5", @2.5f],
            @[@"3", @3.0f],
            @[@"3.5", @3.5f],
            @[@"4", @4.0f],
            @[@"5", @5.0f]
        ];
        for (NSArray *pair in extraOptions) {
            NSString *title = pair[0];
            float rate = [pair[1] floatValue];
            BOOL exists = NO;
            for (id option in options) {
                @try {
                    NSString *existingTitle = [option valueForKey:@"title"];
                    if ([existingTitle isEqualToString:title]) {
                        exists = YES;
                        break;
                    }
                } @catch (...) {}
            }
            if (exists) continue;
            id option = [[%c(YTVarispeedSwitchControllerOption) alloc] initWithTitle:title rate:rate];
            if (option) [options addObject:option];
        }
        [controller setValue:[options copy] forKey:@"_options"];
    }
    %orig;
}
%end

%hook YTAsyncCollectionView
- (id)cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    id cell = %orig;
    if (!cell) return cell;

    NSString *className = NSStringFromClass([cell class]);
    if ([className hasSuffix:@"ASCollectionViewCell"]) {
        SEL nodeSelector = NSSelectorFromString(@"node");
        if ([cell respondsToSelector:nodeSelector]) {
            id node = ((id(*)(id,SEL))objc_msgSend)(cell, nodeSelector);
            NSString *identifier = [node accessibilityIdentifier];
            if ((IS_ENABLED(HideShortsShelf) && ([identifier isEqualToString:@"eml.shorts-grid"] ||
                                                [identifier isEqualToString:@"eml.shorts-shelf"])) ||
                (IS_ENABLED(HideContinueWatching) && [identifier isEqualToString:@"horizontal_video_shelf.eml"])) {
                [self deleteItemsAtIndexPaths:@[indexPath]];
            }
        }
    } else if ([className isEqualToString:@"YTReelShelfCell"] && IS_ENABLED(HideShortsShelf)) {
        [self deleteItemsAtIndexPaths:@[indexPath]];
    } else if ([className isEqualToString:@"YTHorizontalCardListCell"] && IS_ENABLED(HideContinueWatching)) {
        [self deleteItemsAtIndexPaths:@[indexPath]];
    }
    return cell;
}
%end

%hook YTDefaultSheetController
- (void)addAction:(id)action {
    @try {
        NSString *identifier = [action valueForKey:@"_accessibilityIdentifier"];
        NSDictionary *settingsMap = @{
            @"1": RemoveWatchLaterMenu,
            @"3": RemoveSaveToPlaylistMenu,
            @"5": RemoveShareMenu,
            @"12": RemoveNotInterestedMenu,
            @"31": RemoveDontRecommendMenu,
            @"58": RemoveReportMenu
        };
        NSString *settingKey = settingsMap[identifier];
        if (settingKey && IS_ENABLED(settingKey)) return;
    } @catch (...) {}
    %orig;
}
%end
