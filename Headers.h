// Perferences and headers
// For Tweak.x
#import <YouTubeHeader/_ASDisplayView.h>
#import <YouTubeHeader/YTIIcon.h>
#import <YouTubeHeader/YTRightNavigationButtons.h>
#import <YouTubeHeader/YTIElementRenderer.h>
#import <YouTubeHeader/YTPlayerBarController.h>
#import <YouTubeHeader/YTPlayerViewController.h>
#import <YouTubeHeader/YTWatchController.h>
#import <YouTubeHeader/YTIMenuConditionalServiceItemRenderer.h>
#import <YouTubeHeader/YTIPivotBarRenderer.h>
#import <YouTubeHeader/YTPivotBarItemView.h>
#import <YouTubeHeader/YTActionSheetAction.h>
#import <YouTubeHeader/YTIMenuItemSupportedRenderers.h>
#import <YouTubeHeader/YTMainAppVideoPlayerOverlayViewController.h>
#import <YouTubeHeader/YTVideoQualitySwitchOriginalController.h>
#import <YouTubeHeader/YTVideoQualitySwitchRedesignedController.h>
#import <YouTubeHeader/YTInnerTubeCollectionViewController.h>
#import <YouTubeHeader/YTIShowFullscreenInterstitialCommand.h>
#import <YouTubeHeader/YTISectionListRenderer.h>
#import <YouTubeHeader/YTIShelfRenderer.h>
#import <YouTubeHeader/YTIWatchNextResponse.h>
#import <YouTubeHeader/YTPlayerOverlay.h>
#import <YouTubeHeader/YTPlayerOverlayProvider.h>
#import <YouTubeHeader/YTReelModel.h>
#import <YouTubeHeader/YTAlertView.h>
#import <dlfcn.h>

// For Settings.x
#import <PSHeader/Misc.h>
#import <YouTubeHeader/YTSettingsGroupData.h>
#import <YouTubeHeader/YTSettingsPickerViewController.h>
#import <YouTubeHeader/YTSettingsSectionItem.h>
#import <YouTubeHeader/YTSearchableSettingsViewController.h>
#import <YouTubeHeader/YTSettingsSectionItemManager.h>
#import <YouTubeHeader/YTSettingsViewController.h>
#import <YouTubeHeader/YTToastResponderEvent.h>
#import <YouTubeHeader/YTUIUtils.h>

#define IS_ENABLED(k) [[NSUserDefaults standardUserDefaults] boolForKey:k]
#define INTFORVAL(v) [[NSUserDefaults standardUserDefaults] integerForKey:v]
// Cache
#define AutoClearCache @"YouModAutoClearCache"
// Ads & Privacy
#define NoAds @"YouModNoAds"
#define HideContinueWatching @"YouModHideContinueWatching"
#define NoPromotionCards @"YouModNoPromotionCards"
// Appearance
#define OLEDKeyboard @"YouModEnablesOLEDKeyboard"
#define OLEDMode @"YouModOLEDMode"
// Navigation bar
#define HideYTLogo @"YouModHideYTLogo"
#define YTPremiumLogo @"YouModYTPremiumLogo"
#define HideNoti @"YouModHideNotificationButton"
#define HideSearch @"YouModHideSearchButton"
#define HideVoiceSearch @"YouModHideVoiceSearchButton"
#define HideCastButtonNav @"YouModHideCastButtonNavigationBar"
#define StickyNavbar @"YouModStickyNavbar"
// Feed
#define HideSubbar @"YouModHideSubbar"
#define HideGenMusicShelf @"YouModHideGenMusicShelf"
#define HideShortsShelf @"YouModHideShortsShelf"
#define HideSearchHis @"YouModHideSearchHistoryAndSuggestions"
#define HideSubButton @"YouModHideSubscribeButton"
#define HideShoppingButton @"YouModHideShoppingButton"
#define HideMemberButton @"YouModHideMemberButton"
// Player
#define HideAutoPlayToggle @"YouModHideAutoPlayToggle"
#define HideCaptionsButton @"YouModHideCaptionsButton"
#define HideCastButtonPlayer @"YouModHideCastButtonPlayer"
#define HidePrevButton @"YouModHidePrevButton"
#define HideNextButton @"YouModHideNextButton"
#define RemoveDarkOverlay @"YouModRemoveDarkOverlay"
#define HideEndScreenCards @"YouModHideEndScreenCards"
#define HideWaterMark @"YouModHideWaterMark"
#define DisablesDoubleTap @"YouModDisablesDoubleTap"
#define DisablesLongHold @"YouModDisablesLongHold"
#define AutoExitFullScreen @"YouModAutoExitFullScreen"
#define DisablesShowRemaining @"YouModDisablesShowRemainingTime"
#define AlwaysShowRemaining @"YouModAlwaysShowRemainingTime"
#define HideFullAction @"YouModHideFullScreenAction"
#define HideFullvidTitle @"YouModHideFullscreenVideoTitle"
#define StopAutoplayVideo @"YouModStopAutoplayVideo"
#define HideContentWarning @"YouModHideContentWarning"
// #define HideRelateVideo @"YouModHideRelateVideoOnFinish"
#define AutoFullScreen @"YouModAutoFullScreen"
#define OldQualityPicker @"YouModUseOldQualityPicker"
#define HideRelatedUnderPlayer @"YouModHideRelatedUnderPlayer"
#define HideRelatedOnFinish @"YouModHideRelatedOnFinish"
#define PersistentProgressBar @"YouModPersistentProgressBar"
#define RedProgressBar @"YouModRedProgressBar"
#define ReplacePrevNext @"YouModReplacePrevNext"
#define BackgroundPlayback @"YouModBackgroundPlayback"
#define PortraitFullscreen @"YouModPortraitFullscreen"
#define Miniplayer @"YouModForceMiniplayer"
#define PauseOnOverlay @"YouModPauseOnOverlay"
#define NoFreeZoom @"YouModDisableFreeZoom"
#define DontSnapToChapter @"YouModDontSnapToChapter"
#define StickSortComments @"YouModStickSortComments"
#define HideSortComments @"YouModHideSortComments"
#define CopyWithTimestamp @"YouModCopyLinkOnPause"
#define VideoEndTime @"YouModVideoEndTime"
#define Format24Hr @"YouMod24HourEndTime"
#define ExtraSpeedOptions @"YouModExtraSpeedOptions"
#define DisableAutoCaptions @"YouModDisableAutoCaptions"
#define DisableHints @"YouModDisableHints"
#define HideLikeButton @"YouModHideLikeButton"
#define HideDisLikeButton @"YouModHideDisLikeButton"
#define HideShareButton @"YouModHideShareButton"
#define HideDownloadButton @"YouModHideDownloadButton"
#define HideClipButton @"YouModHideClipButton"
#define HideRemixButton @"YouModHideRemixButton"
#define HideSaveButton @"YouModHideSaveButton"
// Shorts
#define HideShortsLikeButton @"YouModHideShortsLikeButton"
#define HideShortsDisLikeButton @"YouModHideShortsDisLikeButton"
#define HideShortsCommentButton @"YouModHideShortsCommentButton"
#define HideShortsShareButton @"YouModHideShortsShareButton"
#define HideShortsRemixButton @"YouModHideShortsRemixButton"
#define HideShortsMetaButton @"YouModHideShortsMetaButton"
#define HideShortsProducts @"YouModHideShortsProducts"
#define HideShortsRecbar @"YouModHideShortsRecbar"
#define HideShortsCommit @"YouModHideShortsCommit"
#define HideShortsSubscriptButton @"YouModHideShortsSubscriptButton"
#define HideShortsLiveButton @"YouModHideShortsLiveButton"
#define HideShortsToVideo @"YouModHideShortsToVideo"
#define EnablesShortsQuality @"YouModEnablesShortsQuality"
#define ShowShortsSeekbar @"YouModShowShortsSeekbar"
#define AutoSkipShorts @"YouModAutoSkipShorts"
#define ShortsToRegular @"YouModOpenShortsAsRegular"
#define HideShortsLogo @"YouModHideShortsLogo"
#define HideShortsChannelName @"YouModHideShortsChannelName"
#define HideShortsDescription @"YouModHideShortsDescription"
#define HideShortsSubscriptions @"YouModHideShortsSubscriptions"
// Tab bar
#define DefaultTab @"YouModDefaultStartupTab"
#define HideTabIndi @"YouModHideTabIndicators"
#define HideTabLabels @"YouModHideTabLabels"
#define HideHomeTab @"YouModHideHomeTab"
#define HideShortsTab @"YouModHideShortsTab"
#define HideCreateButton @"YouModHideCreateButton"
#define HideSubscriptTab @"YouModHideSubscriptionsTab"
// Miscellaneous
#define DisablesShortsPiP @"YouModTrytoDisablesShortsPiP"
#define BlockUpgradeDialogs @"YouModBlockUpgradeDialogs"
#define HideAreYouThereDialog @"YouModHideAreYouThereDialog"
#define FixesSlowMiniPlayer @"YouModFixesSlowMiniPlayer"
#define DisablesNewMiniPlayer @"YouModDisablesNewMiniPlayer"
#define DisablesSnackBar @"YouModDisablesSnackBar"
#define HideStartupAni @"YouModHideStartupAnimations"
#define HidePlayInNextQueue @"YouModHidePlayInNextQueue"
#define RemoveWatchLaterMenu @"YouModRemoveWatchLaterMenu"
#define RemoveSaveToPlaylistMenu @"YouModRemoveSaveToPlaylistMenu"
#define RemoveShareMenu @"YouModRemoveShareMenu"
#define RemoveNotInterestedMenu @"YouModRemoveNotInterestedMenu"
#define RemoveDontRecommendMenu @"YouModRemoveDontRecommendMenu"
#define RemoveReportMenu @"YouModRemoveReportMenu"
#define HideLikeDislikeVotes @"YouModHideLikeDislikeVotes"
#define HideHUDMsgs @"YouModHideHUDMessages"
#define SponsorBlockEnabled @"YouModSponsorBlockEnabled"
#define SBSkipSponsors @"YouModSBSkipSponsors"
#define SBSkipIntros @"YouModSBSkipIntros"
#define SBSkipOutros @"YouModSBSkipOutros"
#define SBSkipInteraction @"YouModSBSkipInteraction"
#define SBSkipSelfPromo @"YouModSBSkipSelfPromo"
#define SBSkipNonMusic @"YouModSBSkipNonMusic"
#define SBShowToast @"YouModSBShowToast"

#define YT_BUNDLE_ID @"com.google.ios.youtube"
#define YT_NAME @"YouTube"

@interface YTITopbarLogoRenderer : NSObject
@property(readonly, nonatomic) YTIIcon *iconImage;
@end

@interface YTRightNavigationButtons (YouMod)
@property (nonatomic, strong) YTQTMButton *notificationButton;
@property (nonatomic, strong) YTQTMButton *searchButton;
@end

@interface YTNavigationBarTitleView : UIView
@end

@interface YTChipCloudCell : UICollectionViewCell
@end

@interface YTSearchViewController : UIViewController
@end

@interface YTPlayabilityResolutionUserActionUIController : NSObject
- (void)confirmAlertDidPressConfirm;
@end

@interface YTPlayabilityResolutionUserActionUIControllerImpl : NSObject
- (void)confirmAlertDidPressConfirm;
@end

@interface YTPivotBarViewController : UIViewController
- (void)selectItemWithPivotIdentifier:(id)pivotIndentifier;
@end

@interface YTPlayerViewController (YouMod)
- (void)YouModAutoFullscreen;
@end

@interface YTDataUtils : NSObject
+ (id)spamSignalsDictionary;
+ (id)spamSignalsDictionaryWithoutIDFA;
@end

@interface YTAdsInnerTubeContextDecorator : NSObject
- (void)decorateContext:(id)ctx;
@end

@interface YTAccountScopedAdsInnerTubeContextDecorator : NSObject
- (void)decorateContext:(id)ctx;
@end

@interface YTSectionListViewController : UIViewController
- (void)loadWithModel:(id)model;
@end

@interface YTWatchNextResultsViewController : UIViewController
- (void)setVisibleSections:(NSInteger)sections;
@end

@interface YTSegmentableInlinePlayerBarView : UIView
@property (nonatomic, assign) BOOL enableSnapToChapter;
- (void)setBufferedProgressBarColor:(id)color;
@end

@interface YTAsyncCollectionView : UICollectionView
- (void)deleteItemsAtIndexPaths:(NSArray<NSIndexPath *> *)indexPaths;
@end

@interface YTVarispeedSwitchControllerOption : NSObject
- (instancetype)initWithTitle:(NSString *)title rate:(float)rate;
@end

@interface SSOConfiguration : NSObject
@end

@interface YTVideoQualitySwitchOriginalController (YouMod)
@property (retain, nonatomic) YTVideoQualitySwitchRedesignedController *redesignedController;
@end

@interface UIView (Private)
@property (nonatomic, assign, readonly) BOOL _mapkit_isDarkModeEnabled;
- (UIViewController *)_viewControllerForAncestor;
@end

@interface UIKeyboard : UIView // Regular keyboard
+ (instancetype)activeKeyboard;
@end

@interface UIPredictionViewController : UIViewController // Keyboard with enabled predictions panel
@end

@interface UIKeyboardDockView : UIView // Dock under keyboard for notched devices
@end

@interface UIKBVisualEffectView : UIVisualEffectView
@property (nonatomic, copy, readwrite) NSArray *backgroundEffects;
@end

@interface YTAppDelegate : UIResponder
- (void)YouModAutoClearCache;
@end

// Custom perferences logics
@interface YouModPrefsManager : NSObject <UIDocumentPickerDelegate>
+ (instancetype)sharedManager;
- (void)exportYouModSettingsFromVC:(UIViewController *)vc;
- (void)importYouModSettingsFromVC:(UIViewController *)vc;
- (void)restoreYouModDefaults;
@end
