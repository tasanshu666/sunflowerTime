import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh')
  ];

  /// No description provided for @app_title.
  ///
  /// In zh, this message translates to:
  /// **'小小葵番茄钟'**
  String get app_title;

  /// No description provided for @consent_welcome_title.
  ///
  /// In zh, this message translates to:
  /// **'欢迎使用小小葵番茄钟'**
  String get consent_welcome_title;

  /// No description provided for @consent_compliance_body.
  ///
  /// In zh, this message translates to:
  /// **'· 我们只收集专注时长、打卡等必要数据；\n· 全部数据加密存储在本机，不上传云端；\n· 无账号、无广告、无社交，不采集通讯录与位置。'**
  String get consent_compliance_body;

  /// No description provided for @consent_btn_agree.
  ///
  /// In zh, this message translates to:
  /// **'同意并开始'**
  String get consent_btn_agree;

  /// No description provided for @consent_btn_back_garden.
  ///
  /// In zh, this message translates to:
  /// **'返回花园'**
  String get consent_btn_back_garden;

  /// No description provided for @consent_update_notice.
  ///
  /// In zh, this message translates to:
  /// **'隐私政策已更新（{version}），请重新阅读并确认。'**
  String consent_update_notice(String version);

  /// No description provided for @consent_btn_disagree.
  ///
  /// In zh, this message translates to:
  /// **'不同意'**
  String get consent_btn_disagree;

  /// No description provided for @consent_view_policy.
  ///
  /// In zh, this message translates to:
  /// **'查看完整隐私政策 ›'**
  String get consent_view_policy;

  /// No description provided for @consent_decline_title.
  ///
  /// In zh, this message translates to:
  /// **'为什么需要同意？'**
  String get consent_decline_title;

  /// No description provided for @consent_decline_body.
  ///
  /// In zh, this message translates to:
  /// **'小小葵番茄钟的所有数据都只保存在这台设备上，不会上传到任何服务器，我们需要您同意这份说明才能开始使用。\n\n您可以再看看说明或隐私政策，也可以选择退出应用。'**
  String get consent_decline_body;

  /// No description provided for @consent_decline_stay.
  ///
  /// In zh, this message translates to:
  /// **'再想想'**
  String get consent_decline_stay;

  /// No description provided for @consent_decline_exit.
  ///
  /// In zh, this message translates to:
  /// **'退出应用'**
  String get consent_decline_exit;

  /// No description provided for @consent_data_title.
  ///
  /// In zh, this message translates to:
  /// **'这个应用里有哪些数据'**
  String get consent_data_title;

  /// No description provided for @consent_data_focus.
  ///
  /// In zh, this message translates to:
  /// **'专注计时与任务打卡记录'**
  String get consent_data_focus;

  /// No description provided for @consent_data_garden.
  ///
  /// In zh, this message translates to:
  /// **'花园植物与孩子资料（昵称、头像）'**
  String get consent_data_garden;

  /// No description provided for @consent_data_local.
  ///
  /// In zh, this message translates to:
  /// **'全部加密存储在本机，卸载后本机数据删除；家长 PIN 存于系统安全区，重装后仍保留'**
  String get consent_data_local;

  /// No description provided for @consent_data_none.
  ///
  /// In zh, this message translates to:
  /// **'无账号、无广告、无追踪，不联网上传'**
  String get consent_data_none;

  /// No description provided for @privacy_policy_title.
  ///
  /// In zh, this message translates to:
  /// **'隐私政策'**
  String get privacy_policy_title;

  /// No description provided for @privacy_policy_load_failed.
  ///
  /// In zh, this message translates to:
  /// **'政策内容加载失败，请重试。'**
  String get privacy_policy_load_failed;

  /// No description provided for @parent_settings_entry_privacy_sub.
  ///
  /// In zh, this message translates to:
  /// **'应用内随时查看完整隐私政策'**
  String get parent_settings_entry_privacy_sub;

  /// No description provided for @shared_lang_title.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get shared_lang_title;

  /// No description provided for @shared_lang_follow_system.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get shared_lang_follow_system;

  /// No description provided for @shared_ok.
  ///
  /// In zh, this message translates to:
  /// **'确定'**
  String get shared_ok;

  /// No description provided for @shared_unlimited.
  ///
  /// In zh, this message translates to:
  /// **'不限'**
  String get shared_unlimited;

  /// No description provided for @parent_settings_lang_entry.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get parent_settings_lang_entry;

  /// No description provided for @premium_gate_feature_one_click_care.
  ///
  /// In zh, this message translates to:
  /// **'花园一键操作'**
  String get premium_gate_feature_one_click_care;

  /// No description provided for @premium_gate_feature_pot_capacity.
  ///
  /// In zh, this message translates to:
  /// **'更多花盆'**
  String get premium_gate_feature_pot_capacity;

  /// No description provided for @premium_gate_feature_parent_report.
  ///
  /// In zh, this message translates to:
  /// **'家长专注报告'**
  String get premium_gate_feature_parent_report;

  /// No description provided for @premium_gate_feature_task_templates.
  ///
  /// In zh, this message translates to:
  /// **'更多成长项模板'**
  String get premium_gate_feature_task_templates;

  /// No description provided for @premium_gate_feature_reward_templates.
  ///
  /// In zh, this message translates to:
  /// **'更多奖励模板'**
  String get premium_gate_feature_reward_templates;

  /// No description provided for @premium_gate_feature_multi_child.
  ///
  /// In zh, this message translates to:
  /// **'多孩子档案'**
  String get premium_gate_feature_multi_child;

  /// No description provided for @premium_gate_feature_deep_report.
  ///
  /// In zh, this message translates to:
  /// **'深度专注报告'**
  String get premium_gate_feature_deep_report;

  /// No description provided for @premium_gate_feature_export_share.
  ///
  /// In zh, this message translates to:
  /// **'数据导出与分享'**
  String get premium_gate_feature_export_share;

  /// No description provided for @premium_gate_feature_memoir_export.
  ///
  /// In zh, this message translates to:
  /// **'纪念册导出'**
  String get premium_gate_feature_memoir_export;

  /// No description provided for @premium_gate_feature_family_sharing.
  ///
  /// In zh, this message translates to:
  /// **'家庭共享'**
  String get premium_gate_feature_family_sharing;

  /// No description provided for @premium_gate_feature_title_perks.
  ///
  /// In zh, this message translates to:
  /// **'称号专属属性'**
  String get premium_gate_feature_title_perks;

  /// No description provided for @premium_gate_feature_guard_ultimate.
  ///
  /// In zh, this message translates to:
  /// **'守卫大招'**
  String get premium_gate_feature_guard_ultimate;

  /// No description provided for @guard_ultimate_empty_hint.
  ///
  /// In zh, this message translates to:
  /// **'能量不足，专注可以攒能量哦'**
  String get guard_ultimate_empty_hint;

  /// No description provided for @guard_ultimate_empty_hint_light.
  ///
  /// In zh, this message translates to:
  /// **'请专注去获得能量吧'**
  String get guard_ultimate_empty_hint_light;

  /// No description provided for @guard_ultimate_locked_hint.
  ///
  /// In zh, this message translates to:
  /// **'需要解锁完整版才能释放专属技能'**
  String get guard_ultimate_locked_hint;

  /// No description provided for @guard_ultimate_help_title.
  ///
  /// In zh, this message translates to:
  /// **'向日葵技能怎么用'**
  String get guard_ultimate_help_title;

  /// No description provided for @guard_ultimate_help_body.
  ///
  /// In zh, this message translates to:
  /// **'专注 {minutes} 分钟攒 1 格能量，最多 {cells} 格。守卫战斗中点向日葵战士释放大招，无视闪避、清空当前所有怪物！'**
  String guard_ultimate_help_body(String minutes, String cells);

  /// No description provided for @guard_ultimate_help_confirm.
  ///
  /// In zh, this message translates to:
  /// **'知道了'**
  String get guard_ultimate_help_confirm;

  /// No description provided for @guard_ultimate_help_premium_hint.
  ///
  /// In zh, this message translates to:
  /// **'完整版可解锁向日葵战士技能'**
  String get guard_ultimate_help_premium_hint;

  /// No description provided for @guard_ultimate_lock_semantics.
  ///
  /// In zh, this message translates to:
  /// **'买断后可用'**
  String get guard_ultimate_lock_semantics;

  /// No description provided for @guard_ultimate_energy_semantics.
  ///
  /// In zh, this message translates to:
  /// **'大招能量 {cell}：{percent}%'**
  String guard_ultimate_energy_semantics(String cell, String percent);

  /// No description provided for @premium_gate_upsell_title.
  ///
  /// In zh, this message translates to:
  /// **'解锁「{name}」'**
  String premium_gate_upsell_title(String name);

  /// No description provided for @premium_gate_upsell_subtitle.
  ///
  /// In zh, this message translates to:
  /// **'一次买断，永久解锁全部功能'**
  String get premium_gate_upsell_subtitle;

  /// No description provided for @premium_gate_upsell_btn.
  ///
  /// In zh, this message translates to:
  /// **'查看详情'**
  String get premium_gate_upsell_btn;

  /// No description provided for @premium_gate_upsell_dialog_title.
  ///
  /// In zh, this message translates to:
  /// **'升级解锁'**
  String get premium_gate_upsell_dialog_title;

  /// No description provided for @premium_gate_upsell_dialog_message.
  ///
  /// In zh, this message translates to:
  /// **'「{name}」需要一次性买断解锁。'**
  String premium_gate_upsell_dialog_message(String name);

  /// No description provided for @premium_gate_later.
  ///
  /// In zh, this message translates to:
  /// **'稍后'**
  String get premium_gate_later;

  /// No description provided for @premium_gate_unlock_all.
  ///
  /// In zh, this message translates to:
  /// **'解锁全部功能'**
  String get premium_gate_unlock_all;

  /// No description provided for @premium_quota_snack.
  ///
  /// In zh, this message translates to:
  /// **'免费版最多 {limit}（当前 {count}），删除多余内容后即可新增'**
  String premium_quota_snack(String limit, int count);

  /// No description provided for @child_lock_title.
  ///
  /// In zh, this message translates to:
  /// **'睡觉时间'**
  String get child_lock_title;

  /// No description provided for @child_lock_sleeping.
  ///
  /// In zh, this message translates to:
  /// **'🌻 向日葵睡觉中'**
  String get child_lock_sleeping;

  /// No description provided for @child_lock_body.
  ///
  /// In zh, this message translates to:
  /// **'晚上 {hour}:00 后向日葵要休息啦，明天再陪你专注~'**
  String child_lock_body(int hour);

  /// No description provided for @child_rest_title.
  ///
  /// In zh, this message translates to:
  /// **'休息一下'**
  String get child_rest_title;

  /// No description provided for @child_rest_body.
  ///
  /// In zh, this message translates to:
  /// **'休息一下，喝口水～ 还剩 {sec} 秒'**
  String child_rest_body(int sec);

  /// No description provided for @child_rest_done.
  ///
  /// In zh, this message translates to:
  /// **'我休息好了'**
  String get child_rest_done;

  /// No description provided for @child_eyecare_countdown.
  ///
  /// In zh, this message translates to:
  /// **'还剩 {sec} 秒'**
  String child_eyecare_countdown(int sec);

  /// No description provided for @child_eyecare_title.
  ///
  /// In zh, this message translates to:
  /// **'眼睛休息一下吧'**
  String get child_eyecare_title;

  /// No description provided for @shared_back.
  ///
  /// In zh, this message translates to:
  /// **'返回'**
  String get shared_back;

  /// No description provided for @shared_start_focus.
  ///
  /// In zh, this message translates to:
  /// **'开始专注'**
  String get shared_start_focus;

  /// No description provided for @shared_sunlight.
  ///
  /// In zh, this message translates to:
  /// **'阳光'**
  String get shared_sunlight;

  /// No description provided for @child_today_sunlight_title.
  ///
  /// In zh, this message translates to:
  /// **'今日获取阳光'**
  String get child_today_sunlight_title;

  /// No description provided for @child_today_focus_label.
  ///
  /// In zh, this message translates to:
  /// **'今日专注'**
  String get child_today_focus_label;

  /// No description provided for @child_today_minutes.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分钟'**
  String child_today_minutes(int minutes);

  /// No description provided for @child_today_focus_count.
  ///
  /// In zh, this message translates to:
  /// **'· {count} 次'**
  String child_today_focus_count(int count);

  /// No description provided for @child_today_growth_label.
  ///
  /// In zh, this message translates to:
  /// **'今日成长'**
  String get child_today_growth_label;

  /// No description provided for @child_today_all_done.
  ///
  /// In zh, this message translates to:
  /// **'全部完成 🌻'**
  String get child_today_all_done;

  /// No description provided for @child_today_growth_hint.
  ///
  /// In zh, this message translates to:
  /// **'想赚成长阳光？从「成长」里点具体项目开始专注 🌻'**
  String get child_today_growth_hint;

  /// No description provided for @child_settle_secs.
  ///
  /// In zh, this message translates to:
  /// **'{sec} 秒'**
  String child_settle_secs(int sec);

  /// No description provided for @child_settle_mins.
  ///
  /// In zh, this message translates to:
  /// **'{min} 分钟'**
  String child_settle_mins(int min);

  /// No description provided for @child_settle_min_sec.
  ///
  /// In zh, this message translates to:
  /// **'{min} 分 {sec} 秒'**
  String child_settle_min_sec(int min, int sec);

  /// No description provided for @child_settle_task_label.
  ///
  /// In zh, this message translates to:
  /// **'成长项'**
  String get child_settle_task_label;

  /// No description provided for @child_settle_task_skipped.
  ///
  /// In zh, this message translates to:
  /// **'成长项结算没能完成，不影响本次专注阳光'**
  String get child_settle_task_skipped;

  /// No description provided for @child_settle_task_capped.
  ///
  /// In zh, this message translates to:
  /// **'（今日阳光已达上限，本次只到账 {sun} ☀）'**
  String child_settle_task_capped(String sun);

  /// No description provided for @child_settle_task_done.
  ///
  /// In zh, this message translates to:
  /// **'成长项「{name}」完成 +{sun} ☀{capped}'**
  String child_settle_task_done(String capped, String name, String sun);

  /// No description provided for @child_settle_task_progress.
  ///
  /// In zh, this message translates to:
  /// **'成长项「{name}」还差一点，下次专注够时长就算上啦 🌻'**
  String child_settle_task_progress(String name);

  /// No description provided for @child_settle_task_partial.
  ///
  /// In zh, this message translates to:
  /// **'提前结束 · 实际 {minutes} 分钟 · 完成度 {percent}% · 得 {sun} 阳光'**
  String child_settle_task_partial(int minutes, int percent, String sun);

  /// No description provided for @child_settle_title.
  ///
  /// In zh, this message translates to:
  /// **'专注结束啦'**
  String get child_settle_title;

  /// No description provided for @child_settle_this_session.
  ///
  /// In zh, this message translates to:
  /// **'本次专注'**
  String get child_settle_this_session;

  /// No description provided for @child_settle_collected.
  ///
  /// In zh, this message translates to:
  /// **'收集阳光'**
  String get child_settle_collected;

  /// No description provided for @child_settle_eyecare_reward.
  ///
  /// In zh, this message translates to:
  /// **'护眼奖励'**
  String get child_settle_eyecare_reward;

  /// No description provided for @child_settle_task_reward.
  ///
  /// In zh, this message translates to:
  /// **'任务奖励'**
  String get child_settle_task_reward;

  /// No description provided for @child_settle_voucher_bonus.
  ///
  /// In zh, this message translates to:
  /// **'券加成'**
  String get child_settle_voucher_bonus;

  /// No description provided for @child_settle_today_total.
  ///
  /// In zh, this message translates to:
  /// **'今日累计'**
  String get child_settle_today_total;

  /// No description provided for @child_settle_balance.
  ///
  /// In zh, this message translates to:
  /// **'拥有阳光'**
  String get child_settle_balance;

  /// No description provided for @child_settle_too_short.
  ///
  /// In zh, this message translates to:
  /// **'这次太短啦，向日葵没来得及收集阳光（≥5 分钟才有产出哦）'**
  String get child_settle_too_short;

  /// No description provided for @child_settle_cap_title.
  ///
  /// In zh, this message translates to:
  /// **'🌻 今天专注额度用完啦'**
  String get child_settle_cap_title;

  /// No description provided for @child_settle_cap_body_detail.
  ///
  /// In zh, this message translates to:
  /// **'超出额度的部分就不再收集阳光了{detail}。{cheer}'**
  String child_settle_cap_body_detail(String cheer, String detail);

  /// No description provided for @child_settle_cap_orig_vs_net.
  ///
  /// In zh, this message translates to:
  /// **'（原本 {raw} ☀️，实到 {net} ☀️）'**
  String child_settle_cap_orig_vs_net(String net, String raw);

  /// No description provided for @child_settle_cap_cheer.
  ///
  /// In zh, this message translates to:
  /// **'今天已经很棒啦，明天再来吧！'**
  String get child_settle_cap_cheer;

  /// No description provided for @child_settle_home.
  ///
  /// In zh, this message translates to:
  /// **'回首页'**
  String get child_settle_home;

  /// No description provided for @child_feedback_collected.
  ///
  /// In zh, this message translates to:
  /// **'太好了，又收集到阳光了。'**
  String get child_feedback_collected;

  /// No description provided for @child_feedback_welcome_back.
  ///
  /// In zh, this message translates to:
  /// **'欢迎回来'**
  String get child_feedback_welcome_back;

  /// No description provided for @child_feedback_rest_hint.
  ///
  /// In zh, this message translates to:
  /// **'休息一下就回来哦'**
  String get child_feedback_rest_hint;

  /// No description provided for @child_feedback_miss.
  ///
  /// In zh, this message translates to:
  /// **'向日葵想你了，回来看看吧'**
  String get child_feedback_miss;

  /// No description provided for @child_avatar_pick.
  ///
  /// In zh, this message translates to:
  /// **'选择头像'**
  String get child_avatar_pick;

  /// No description provided for @child_avatar_hint.
  ///
  /// In zh, this message translates to:
  /// **'种下过的植物可以拿来当头像'**
  String get child_avatar_hint;

  /// No description provided for @child_cap_single_title.
  ///
  /// In zh, this message translates to:
  /// **'休息一下，等会再来玩'**
  String get child_cap_single_title;

  /// No description provided for @child_cap_daily_title.
  ///
  /// In zh, this message translates to:
  /// **'先歇一会儿吧'**
  String get child_cap_daily_title;

  /// No description provided for @child_cap_single_body.
  ///
  /// In zh, this message translates to:
  /// **'已经连续玩 {minutes} 分钟啦，让眼睛休息一下'**
  String child_cap_single_body(int minutes);

  /// No description provided for @child_cap_daily_body.
  ///
  /// In zh, this message translates to:
  /// **'今天逛 App 的时间用完啦'**
  String get child_cap_daily_body;

  /// No description provided for @child_cap_chip_rest.
  ///
  /// In zh, this message translates to:
  /// **'休息一会'**
  String get child_cap_chip_rest;

  /// No description provided for @child_cap_chip_daily.
  ///
  /// In zh, this message translates to:
  /// **'今日上限'**
  String get child_cap_chip_daily;

  /// No description provided for @child_cap_unlock_in.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分钟后解锁'**
  String child_cap_unlock_in(int minutes);

  /// No description provided for @child_cap_minutes.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分钟'**
  String child_cap_minutes(int minutes);

  /// No description provided for @child_cap_chip_go_today.
  ///
  /// In zh, this message translates to:
  /// **'去「今日」'**
  String get child_cap_chip_go_today;

  /// No description provided for @child_cap_chip_earn.
  ///
  /// In zh, this message translates to:
  /// **'专注赚阳光'**
  String get child_cap_chip_earn;

  /// No description provided for @child_cap_btn_go_focus.
  ///
  /// In zh, this message translates to:
  /// **'去「今日」开始专注 🌻'**
  String get child_cap_btn_go_focus;

  /// No description provided for @child_cap_ok.
  ///
  /// In zh, this message translates to:
  /// **'知道啦'**
  String get child_cap_ok;

  /// No description provided for @child_entry_pick_duration.
  ///
  /// In zh, this message translates to:
  /// **'这次想专注多久？'**
  String get child_entry_pick_duration;

  /// No description provided for @child_entry_cap_daily.
  ///
  /// In zh, this message translates to:
  /// **'今天的专注时间已经用完啦（每日上限 {cap} 分钟），明天再来'**
  String child_entry_cap_daily(int cap);

  /// No description provided for @child_entry_remaining_today.
  ///
  /// In zh, this message translates to:
  /// **'今天还可以专注 {minutes} 分钟（每日上限 {cap} 分钟）'**
  String child_entry_remaining_today(int cap, int minutes);

  /// No description provided for @child_entry_free.
  ///
  /// In zh, this message translates to:
  /// **'自由'**
  String get child_entry_free;

  /// No description provided for @child_entry_custom.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get child_entry_custom;

  /// No description provided for @child_entry_custom_title.
  ///
  /// In zh, this message translates to:
  /// **'自定义时长（分钟）'**
  String get child_entry_custom_title;

  /// No description provided for @child_entry_quota_empty.
  ///
  /// In zh, this message translates to:
  /// **'今日额度已用完'**
  String get child_entry_quota_empty;

  /// No description provided for @child_entry_custom_hint_max.
  ///
  /// In zh, this message translates to:
  /// **'可选 {max} 分钟以内'**
  String child_entry_custom_hint_max(int max);

  /// No description provided for @child_entry_custom_hint_capped.
  ///
  /// In zh, this message translates to:
  /// **'可选 {max} 分钟以内（受今日剩余额度限制）'**
  String child_entry_custom_hint_capped(int max);

  /// No description provided for @child_entry_options_title.
  ///
  /// In zh, this message translates to:
  /// **'专注时的小设置'**
  String get child_entry_options_title;

  /// No description provided for @child_entry_dnd.
  ///
  /// In zh, this message translates to:
  /// **'屏蔽通知（勿扰）'**
  String get child_entry_dnd;

  /// No description provided for @child_entry_dnd_hint.
  ///
  /// In zh, this message translates to:
  /// **'专注时屏蔽短信/来电等打扰'**
  String get child_entry_dnd_hint;

  /// No description provided for @child_entry_sound.
  ///
  /// In zh, this message translates to:
  /// **'提示音效'**
  String get child_entry_sound;

  /// No description provided for @child_entry_sound_hint.
  ///
  /// In zh, this message translates to:
  /// **'专注收集阳光时的提示音'**
  String get child_entry_sound_hint;

  /// No description provided for @child_entry_bgm.
  ///
  /// In zh, this message translates to:
  /// **'背景音乐'**
  String get child_entry_bgm;

  /// No description provided for @child_entry_bgm_hint.
  ///
  /// In zh, this message translates to:
  /// **'专注时循环轻柔背景乐'**
  String get child_entry_bgm_hint;

  /// No description provided for @child_entry_minutes.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分钟'**
  String child_entry_minutes(int minutes);

  /// No description provided for @child_entry_cap_snack.
  ///
  /// In zh, this message translates to:
  /// **'今日专注已达上限（{cap} 分钟），明天再来哦'**
  String child_entry_cap_snack(int cap);

  /// No description provided for @child_entry_cap_snack2.
  ///
  /// In zh, this message translates to:
  /// **'今天的专注时间用完啦（上限 {cap} 分钟），明天再来哦'**
  String child_entry_cap_snack2(int cap);

  /// No description provided for @child_entry_remaining_snack.
  ///
  /// In zh, this message translates to:
  /// **'今天只剩 {remaining} 分钟额度了，这次就专注 {minutes} 分钟吧'**
  String child_entry_remaining_snack(int minutes, int remaining);

  /// No description provided for @child_focus_dnd_permission.
  ///
  /// In zh, this message translates to:
  /// **'请在系统设置中开启勿扰权限以屏蔽通知'**
  String get child_focus_dnd_permission;

  /// No description provided for @child_focus_exit_title.
  ///
  /// In zh, this message translates to:
  /// **'确定结束吗？'**
  String get child_focus_exit_title;

  /// No description provided for @child_focus_exit_body.
  ///
  /// In zh, this message translates to:
  /// **'向日葵还在这儿陪着你，要现在结束专注吗？'**
  String get child_focus_exit_body;

  /// No description provided for @child_focus_exit_stay.
  ///
  /// In zh, this message translates to:
  /// **'再坐一会'**
  String get child_focus_exit_stay;

  /// No description provided for @child_focus_exit_end.
  ///
  /// In zh, this message translates to:
  /// **'结束'**
  String get child_focus_exit_end;

  /// No description provided for @child_focus_debug_ff.
  ///
  /// In zh, this message translates to:
  /// **'调试：快进 5 分钟（护眼触发用）'**
  String get child_focus_debug_ff;

  /// No description provided for @child_focus_free_label.
  ///
  /// In zh, this message translates to:
  /// **'自由专注'**
  String get child_focus_free_label;

  /// No description provided for @child_focus_session_label.
  ///
  /// In zh, this message translates to:
  /// **'本次专注'**
  String get child_focus_session_label;

  /// No description provided for @child_focus_dnd_off.
  ///
  /// In zh, this message translates to:
  /// **'未开启勿扰，通知仍会打扰'**
  String get child_focus_dnd_off;

  /// No description provided for @child_focus_dnd_go.
  ///
  /// In zh, this message translates to:
  /// **'去开启'**
  String get child_focus_dnd_go;

  /// No description provided for @child_focus_wait_back.
  ///
  /// In zh, this message translates to:
  /// **'向日葵在等你回来'**
  String get child_focus_wait_back;

  /// No description provided for @child_focus_paused.
  ///
  /// In zh, this message translates to:
  /// **'已暂停'**
  String get child_focus_paused;

  /// No description provided for @child_focus_buffer_eyecare.
  ///
  /// In zh, this message translates to:
  /// **'🌻 让眼睛休息一下吧'**
  String get child_focus_buffer_eyecare;

  /// No description provided for @child_focus_buffer_end.
  ///
  /// In zh, this message translates to:
  /// **'🌻 专注结束啦'**
  String get child_focus_buffer_end;

  /// No description provided for @child_focus_buffer_resume_hint.
  ///
  /// In zh, this message translates to:
  /// **'休息完继续加油哦'**
  String get child_focus_buffer_resume_hint;

  /// No description provided for @child_focus_buffer_eyecare2.
  ///
  /// In zh, this message translates to:
  /// **'让眼睛休息一下吧'**
  String get child_focus_buffer_eyecare2;

  /// No description provided for @child_focus_cap_notice.
  ///
  /// In zh, this message translates to:
  /// **'今天的专注额度用完啦，剩下的时间不再收集阳光，累了随时可以结束哦'**
  String get child_focus_cap_notice;

  /// No description provided for @child_focus_no_touch.
  ///
  /// In zh, this message translates to:
  /// **'本屏不可交互 · 竖屏即可结束'**
  String get child_focus_no_touch;

  /// No description provided for @child_shell_tab_today.
  ///
  /// In zh, this message translates to:
  /// **'今日'**
  String get child_shell_tab_today;

  /// No description provided for @child_shell_tab_growth.
  ///
  /// In zh, this message translates to:
  /// **'成长'**
  String get child_shell_tab_growth;

  /// No description provided for @child_shell_tab_garden.
  ///
  /// In zh, this message translates to:
  /// **'花园'**
  String get child_shell_tab_garden;

  /// No description provided for @child_shell_tab_store.
  ///
  /// In zh, this message translates to:
  /// **'商店'**
  String get child_shell_tab_store;

  /// No description provided for @child_shell_tab_mine.
  ///
  /// In zh, this message translates to:
  /// **'我的'**
  String get child_shell_tab_mine;

  /// No description provided for @child_shell_verify_title.
  ///
  /// In zh, this message translates to:
  /// **'🎉 家长已确认你的兑换'**
  String get child_shell_verify_title;

  /// No description provided for @child_shell_item_reward.
  ///
  /// In zh, this message translates to:
  /// **'奖励'**
  String get child_shell_item_reward;

  /// No description provided for @child_shell_item_cost.
  ///
  /// In zh, this message translates to:
  /// **'-{sun} 阳光'**
  String child_shell_item_cost(int sun);

  /// No description provided for @child_shell_verify_total.
  ///
  /// In zh, this message translates to:
  /// **'共扣除 {total} 阳光'**
  String child_shell_verify_total(int total);

  /// No description provided for @child_shell_reject_title.
  ///
  /// In zh, this message translates to:
  /// **'🚫 兑换未被通过'**
  String get child_shell_reject_title;

  /// No description provided for @child_shell_reject_subtitle.
  ///
  /// In zh, this message translates to:
  /// **'（{note}）'**
  String child_shell_reject_subtitle(String note);

  /// No description provided for @child_shell_reject_reason.
  ///
  /// In zh, this message translates to:
  /// **'家长拒绝了该申请'**
  String get child_shell_reject_reason;

  /// No description provided for @child_shell_gift_title.
  ///
  /// In zh, this message translates to:
  /// **'🎁 爸爸妈妈送来阳光啦'**
  String get child_shell_gift_title;

  /// No description provided for @child_shell_gift_item_name.
  ///
  /// In zh, this message translates to:
  /// **'家长赠予'**
  String get child_shell_gift_item_name;

  /// No description provided for @child_shell_gift_footer.
  ///
  /// In zh, this message translates to:
  /// **'阳光已经放进你的花园，快去种点什么吧！'**
  String get child_shell_gift_footer;

  /// No description provided for @child_shell_reject_footer.
  ///
  /// In zh, this message translates to:
  /// **'本次阳光未被扣除，可重新兑换其他奖励'**
  String get child_shell_reject_footer;

  /// No description provided for @child_shell_task_footer_capped.
  ///
  /// In zh, this message translates to:
  /// **'今日成长奖励已达上限，本次没有新增阳光'**
  String get child_shell_task_footer_capped;

  /// No description provided for @child_shell_task_footer_partial.
  ///
  /// In zh, this message translates to:
  /// **'共获得 {total} 阳光（{capped} 项今日额度已满，未发放）'**
  String child_shell_task_footer_partial(int capped, int total);

  /// No description provided for @child_shell_task_footer.
  ///
  /// In zh, this message translates to:
  /// **'共获得 {total} 阳光'**
  String child_shell_task_footer(int total);

  /// No description provided for @child_shell_task_title.
  ///
  /// In zh, this message translates to:
  /// **'🎉 家长已确认你的成长任务'**
  String get child_shell_task_title;

  /// No description provided for @child_shell_task_fallback.
  ///
  /// In zh, this message translates to:
  /// **'成长任务'**
  String get child_shell_task_fallback;

  /// No description provided for @child_shell_task_item_sun.
  ///
  /// In zh, this message translates to:
  /// **'+{sun} 阳光'**
  String child_shell_task_item_sun(int sun);

  /// No description provided for @child_shell_task_item_capped.
  ///
  /// In zh, this message translates to:
  /// **'今日额度已满'**
  String get child_shell_task_item_capped;

  /// No description provided for @garden_settle_withered.
  ///
  /// In zh, this message translates to:
  /// **'花朵凋谢，奖励已自动收下：{parts}'**
  String garden_settle_withered(Object parts);

  /// No description provided for @garden_dew_overflow_settled.
  ///
  /// In zh, this message translates to:
  /// **'晨露攒满 3 份，新的已自动收下：{parts}'**
  String garden_dew_overflow_settled(Object parts);

  /// No description provided for @shared_op_failed.
  ///
  /// In zh, this message translates to:
  /// **'操作失败：{error}'**
  String shared_op_failed(Object error);

  /// No description provided for @garden_shovel_refund.
  ///
  /// In zh, this message translates to:
  /// **'铲除成功，返还 {refund} ☀'**
  String garden_shovel_refund(int refund);

  /// No description provided for @garden_shovel_ok.
  ///
  /// In zh, this message translates to:
  /// **'铲除成功'**
  String get garden_shovel_ok;

  /// No description provided for @garden_collect_gift_prefix.
  ///
  /// In zh, this message translates to:
  /// **'盛开的礼物：{body}'**
  String garden_collect_gift_prefix(Object body);

  /// No description provided for @garden_cleared_weed.
  ///
  /// In zh, this message translates to:
  /// **'除草成功'**
  String get garden_cleared_weed;

  /// No description provided for @garden_cleared_pest.
  ///
  /// In zh, this message translates to:
  /// **'除虫成功'**
  String get garden_cleared_pest;

  /// No description provided for @garden_reward_sunlight.
  ///
  /// In zh, this message translates to:
  /// **'+{count} ☀ 阳光'**
  String garden_reward_sunlight(int count);

  /// No description provided for @garden_seed_decomposed.
  ///
  /// In zh, this message translates to:
  /// **'重复的{rarity}种子已分解为 {count} 植物碎片'**
  String garden_seed_decomposed(int count, String rarity);

  /// No description provided for @garden_reward_fragments.
  ///
  /// In zh, this message translates to:
  /// **'+{count} 植物碎片'**
  String garden_reward_fragments(int count);

  /// No description provided for @garden_seed_dropped.
  ///
  /// In zh, this message translates to:
  /// **'掉落{rarity}种子'**
  String garden_seed_dropped(String rarity);

  /// No description provided for @garden_gift_default.
  ///
  /// In zh, this message translates to:
  /// **'收到一份小礼物～'**
  String get garden_gift_default;

  /// No description provided for @garden_fx_sprout.
  ///
  /// In zh, this message translates to:
  /// **'发芽啦！🌱'**
  String get garden_fx_sprout;

  /// No description provided for @garden_fx_grow.
  ///
  /// In zh, this message translates to:
  /// **'长大啦！🌿'**
  String get garden_fx_grow;

  /// No description provided for @garden_fx_bloom.
  ///
  /// In zh, this message translates to:
  /// **'开花啦！🌻'**
  String get garden_fx_bloom;

  /// No description provided for @garden_need_more_sun.
  ///
  /// In zh, this message translates to:
  /// **'阳光不足，还差 {missing} ☀ —— 去专注赚阳光吧'**
  String garden_need_more_sun(int missing);

  /// No description provided for @garden_expand_title.
  ///
  /// In zh, this message translates to:
  /// **'要给花园腾一个花盆吗？'**
  String get garden_expand_title;

  /// No description provided for @garden_row_expand_cost.
  ///
  /// In zh, this message translates to:
  /// **'本次扩容'**
  String get garden_row_expand_cost;

  /// No description provided for @garden_row_balance.
  ///
  /// In zh, this message translates to:
  /// **'当前阳光'**
  String get garden_row_balance;

  /// No description provided for @garden_expand_note.
  ///
  /// In zh, this message translates to:
  /// **'花园容量：{count} 盆 → {next} 盆'**
  String garden_expand_note(int count, int next);

  /// No description provided for @garden_confirm_deduct.
  ///
  /// In zh, this message translates to:
  /// **'确定，扣除'**
  String get garden_confirm_deduct;

  /// No description provided for @garden_batch_none_water.
  ///
  /// In zh, this message translates to:
  /// **'今天没有可浇水的植物'**
  String get garden_batch_none_water;

  /// No description provided for @garden_batch_none_fertilize.
  ///
  /// In zh, this message translates to:
  /// **'今天没有可施肥的植物'**
  String get garden_batch_none_fertilize;

  /// No description provided for @garden_batch_none_care.
  ///
  /// In zh, this message translates to:
  /// **'没有需要护理的植物'**
  String get garden_batch_none_care;

  /// No description provided for @garden_batch_none_collect.
  ///
  /// In zh, this message translates to:
  /// **'暂时没有可以采集的晨露'**
  String get garden_batch_none_collect;

  /// No description provided for @garden_row_total_cost.
  ///
  /// In zh, this message translates to:
  /// **'本次合计扣除'**
  String get garden_row_total_cost;

  /// No description provided for @garden_water_note.
  ///
  /// In zh, this message translates to:
  /// **'将对 {count} 盆植物各浇 1 次水（每盆 {cost} ☀）'**
  String garden_water_note(int count, int cost);

  /// No description provided for @garden_water_note_range.
  ///
  /// In zh, this message translates to:
  /// **'将对 {count} 盆植物各浇 1 次水（每盆 {low}~{high} ☀）'**
  String garden_water_note_range(int count, int low, int high);

  /// No description provided for @garden_fertilize_note.
  ///
  /// In zh, this message translates to:
  /// **'将对 {count} 盆植物各施 1 次肥（每盆 {cost} ☀）'**
  String garden_fertilize_note(int count, int cost);

  /// No description provided for @garden_fertilize_note_range.
  ///
  /// In zh, this message translates to:
  /// **'将对 {count} 盆植物各施 1 次肥（每盆 {low}~{high} ☀）'**
  String garden_fertilize_note_range(int count, int low, int high);

  /// No description provided for @garden_row_cleanup.
  ///
  /// In zh, this message translates to:
  /// **'本次清理'**
  String get garden_row_cleanup;

  /// No description provided for @garden_cleanup_count.
  ///
  /// In zh, this message translates to:
  /// **'{count} 处'**
  String garden_cleanup_count(int count);

  /// 已被 garden_care_note_total 取代（券额度会在批量中途用尽，单次奖励会多报）。保留 key 不删，避免牵动生成物。
  ///
  /// In zh, this message translates to:
  /// **'奖励照常发放：除草 +{weed} ☀ / 除虫 +{pest} ☀'**
  String garden_care_note(int weed, int pest);

  /// No description provided for @garden_care_note_total.
  ///
  /// In zh, this message translates to:
  /// **'共清理 {count} 处，奖励合计 +{total} ☀'**
  String garden_care_note_total(int count, int total);

  /// No description provided for @garden_oneclick_water_title.
  ///
  /// In zh, this message translates to:
  /// **'要一键浇水吗？'**
  String get garden_oneclick_water_title;

  /// No description provided for @garden_oneclick_fertilize_title.
  ///
  /// In zh, this message translates to:
  /// **'要一键施肥吗？'**
  String get garden_oneclick_fertilize_title;

  /// No description provided for @garden_oneclick_care_title.
  ///
  /// In zh, this message translates to:
  /// **'要一键护理吗？'**
  String get garden_oneclick_care_title;

  /// No description provided for @garden_oneclick_water_ok.
  ///
  /// In zh, this message translates to:
  /// **'一键浇水成功 ×{count}'**
  String garden_oneclick_water_ok(int count);

  /// No description provided for @garden_oneclick_fertilize_ok.
  ///
  /// In zh, this message translates to:
  /// **'一键施肥成功 ×{count}'**
  String garden_oneclick_fertilize_ok(int count);

  /// No description provided for @garden_oneclick_care_ok.
  ///
  /// In zh, this message translates to:
  /// **'一键护理成功 ×{count}'**
  String garden_oneclick_care_ok(int count);

  /// No description provided for @garden_guard_buff_water.
  ///
  /// In zh, this message translates to:
  /// **'今日浇水 −1 ☀'**
  String get garden_guard_buff_water;

  /// No description provided for @garden_guard_buff_labor.
  ///
  /// In zh, this message translates to:
  /// **'今日除草除虫 +1 ☀'**
  String get garden_guard_buff_labor;

  /// No description provided for @garden_guard_buff_fertilize.
  ///
  /// In zh, this message translates to:
  /// **'今日施肥 −2 ☀'**
  String get garden_guard_buff_fertilize;

  /// No description provided for @garden_guard_buff_free_water.
  ///
  /// In zh, this message translates to:
  /// **'今日 1 盆浇水免费'**
  String get garden_guard_buff_free_water;

  /// No description provided for @garden_guard_buff_free_fertilize.
  ///
  /// In zh, this message translates to:
  /// **'今日 1 盆施肥免费'**
  String get garden_guard_buff_free_fertilize;

  /// No description provided for @garden_guard_buff_exhausted.
  ///
  /// In zh, this message translates to:
  /// **'已用完'**
  String get garden_guard_buff_exhausted;

  /// No description provided for @garden_pick_plant_title.
  ///
  /// In zh, this message translates to:
  /// **'选择要种的植物'**
  String get garden_pick_plant_title;

  /// No description provided for @garden_cost_free.
  ///
  /// In zh, this message translates to:
  /// **'免费'**
  String get garden_cost_free;

  /// No description provided for @garden_cost_seed.
  ///
  /// In zh, this message translates to:
  /// **'种子'**
  String get garden_cost_seed;

  /// No description provided for @garden_cost_sunlight.
  ///
  /// In zh, this message translates to:
  /// **'{count} 阳光'**
  String garden_cost_sunlight(int count);

  /// No description provided for @garden_reason_no_sun.
  ///
  /// In zh, this message translates to:
  /// **'阳光不足'**
  String get garden_reason_no_sun;

  /// No description provided for @garden_cost_fragments.
  ///
  /// In zh, this message translates to:
  /// **'{count} 植物碎片'**
  String garden_cost_fragments(int count);

  /// No description provided for @garden_reason_no_fragments.
  ///
  /// In zh, this message translates to:
  /// **'植物碎片不足（当前 {count} 片）'**
  String garden_reason_no_fragments(int count);

  /// No description provided for @garden_row_plant.
  ///
  /// In zh, this message translates to:
  /// **'本次种植'**
  String get garden_row_plant;

  /// No description provided for @garden_row_use_seed.
  ///
  /// In zh, this message translates to:
  /// **'使用{rarity}种子'**
  String garden_row_use_seed(String rarity);

  /// No description provided for @garden_seed_count.
  ///
  /// In zh, this message translates to:
  /// **'{count} 粒'**
  String garden_seed_count(int count);

  /// No description provided for @garden_row_seed_balance.
  ///
  /// In zh, this message translates to:
  /// **'当前种子'**
  String get garden_row_seed_balance;

  /// No description provided for @garden_seed_remaining.
  ///
  /// In zh, this message translates to:
  /// **'种下后剩余 {count} 粒'**
  String garden_seed_remaining(int count);

  /// No description provided for @garden_row_use_fragments.
  ///
  /// In zh, this message translates to:
  /// **'使用植物碎片'**
  String get garden_row_use_fragments;

  /// No description provided for @garden_fragment_cost.
  ///
  /// In zh, this message translates to:
  /// **'−{count} 片'**
  String garden_fragment_cost(int count);

  /// No description provided for @garden_row_fragment_balance.
  ///
  /// In zh, this message translates to:
  /// **'当前碎片'**
  String get garden_row_fragment_balance;

  /// No description provided for @garden_fragment_count.
  ///
  /// In zh, this message translates to:
  /// **'{count} 片'**
  String garden_fragment_count(int count);

  /// No description provided for @garden_fragment_remaining.
  ///
  /// In zh, this message translates to:
  /// **'种下后剩余 {count} 片'**
  String garden_fragment_remaining(int count);

  /// No description provided for @garden_sun_remaining.
  ///
  /// In zh, this message translates to:
  /// **'种下后剩余 {count} ☀'**
  String garden_sun_remaining(int count);

  /// No description provided for @garden_unknown_plant.
  ///
  /// In zh, this message translates to:
  /// **'未知植物'**
  String get garden_unknown_plant;

  /// No description provided for @garden_load_failed.
  ///
  /// In zh, this message translates to:
  /// **'加载失败：{error}'**
  String garden_load_failed(Object error);

  /// No description provided for @garden_title.
  ///
  /// In zh, this message translates to:
  /// **'我的花园'**
  String get garden_title;

  /// No description provided for @garden_refresh_tooltip.
  ///
  /// In zh, this message translates to:
  /// **'刷新成长'**
  String get garden_refresh_tooltip;

  /// No description provided for @garden_rarity_common.
  ///
  /// In zh, this message translates to:
  /// **'普通'**
  String get garden_rarity_common;

  /// No description provided for @garden_rarity_premium.
  ///
  /// In zh, this message translates to:
  /// **'精英'**
  String get garden_rarity_premium;

  /// No description provided for @garden_flip_back.
  ///
  /// In zh, this message translates to:
  /// **'点此翻回正面'**
  String get garden_flip_back;

  /// No description provided for @garden_action_water.
  ///
  /// In zh, this message translates to:
  /// **'一键浇水'**
  String get garden_action_water;

  /// No description provided for @garden_action_fertilize.
  ///
  /// In zh, this message translates to:
  /// **'一键施肥'**
  String get garden_action_fertilize;

  /// No description provided for @garden_action_care.
  ///
  /// In zh, this message translates to:
  /// **'一键护理'**
  String get garden_action_care;

  /// No description provided for @garden_action_collect.
  ///
  /// In zh, this message translates to:
  /// **'一键采集'**
  String get garden_action_collect;

  /// No description provided for @garden_oneclick_title.
  ///
  /// In zh, this message translates to:
  /// **'一键操作'**
  String get garden_oneclick_title;

  /// No description provided for @garden_help_sheet_title.
  ///
  /// In zh, this message translates to:
  /// **'碎片与种子'**
  String get garden_help_sheet_title;

  /// No description provided for @garden_help_fragment_title.
  ///
  /// In zh, this message translates to:
  /// **'植物碎片'**
  String get garden_help_fragment_title;

  /// No description provided for @garden_help_fragment_use.
  ///
  /// In zh, this message translates to:
  /// **'种植植物时可以代替阳光支付（精英植物要用碎片兑换）。'**
  String get garden_help_fragment_use;

  /// No description provided for @garden_help_fragment_how.
  ///
  /// In zh, this message translates to:
  /// **'植物开花时的奖励里随机掉落。'**
  String get garden_help_fragment_how;

  /// No description provided for @garden_help_common_seed_title.
  ///
  /// In zh, this message translates to:
  /// **'普通植物种子'**
  String get garden_help_common_seed_title;

  /// No description provided for @garden_help_common_seed_use.
  ///
  /// In zh, this message translates to:
  /// **'免费种下一株普通植物，种下时优先使用（不用扣阳光）。'**
  String get garden_help_common_seed_use;

  /// No description provided for @garden_help_common_seed_how.
  ///
  /// In zh, this message translates to:
  /// **'普通植物开花后小概率掉落；重复的种子会自动变成碎片。'**
  String get garden_help_common_seed_how;

  /// No description provided for @garden_help_premium_seed_title.
  ///
  /// In zh, this message translates to:
  /// **'精英植物种子'**
  String get garden_help_premium_seed_title;

  /// No description provided for @garden_help_premium_seed_use.
  ///
  /// In zh, this message translates to:
  /// **'免费种下一株精英植物，种下时优先使用（不用扣碎片）。'**
  String get garden_help_premium_seed_use;

  /// No description provided for @garden_help_premium_seed_how.
  ///
  /// In zh, this message translates to:
  /// **'精英植物开花后小概率掉落；重复的种子会自动变成碎片。'**
  String get garden_help_premium_seed_how;

  /// No description provided for @garden_help_use_prefix.
  ///
  /// In zh, this message translates to:
  /// **'用途：{text}'**
  String garden_help_use_prefix(Object text);

  /// No description provided for @garden_help_how_prefix.
  ///
  /// In zh, this message translates to:
  /// **'获得：{text}'**
  String garden_help_how_prefix(Object text);

  /// No description provided for @shared_got_it.
  ///
  /// In zh, this message translates to:
  /// **'知道啦'**
  String get shared_got_it;

  /// No description provided for @shared_load_failed.
  ///
  /// In zh, this message translates to:
  /// **'加载失败：{error}'**
  String shared_load_failed(Object error);

  /// No description provided for @shared_retry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get shared_retry;

  /// No description provided for @shared_refresh.
  ///
  /// In zh, this message translates to:
  /// **'刷新'**
  String get shared_refresh;

  /// No description provided for @shared_cancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get shared_cancel;

  /// No description provided for @shared_no_sunlight.
  ///
  /// In zh, this message translates to:
  /// **'阳光不足'**
  String get shared_no_sunlight;

  /// No description provided for @shared_week_quota_full.
  ///
  /// In zh, this message translates to:
  /// **'本周额度已满'**
  String get shared_week_quota_full;

  /// No description provided for @shared_redeem.
  ///
  /// In zh, this message translates to:
  /// **'兑换'**
  String get shared_redeem;

  /// No description provided for @store_title.
  ///
  /// In zh, this message translates to:
  /// **'阳光商店'**
  String get store_title;

  /// No description provided for @store_empty_hint.
  ///
  /// In zh, this message translates to:
  /// **'商店还没上架奖励，请让家长先添加奖励模板'**
  String get store_empty_hint;

  /// No description provided for @store_confirm_title.
  ///
  /// In zh, this message translates to:
  /// **'确认兑换？'**
  String get store_confirm_title;

  /// No description provided for @store_row_item.
  ///
  /// In zh, this message translates to:
  /// **'兑换物品'**
  String get store_row_item;

  /// No description provided for @store_row_cost.
  ///
  /// In zh, this message translates to:
  /// **'消耗阳光'**
  String get store_row_cost;

  /// No description provided for @store_row_available.
  ///
  /// In zh, this message translates to:
  /// **'可用阳光'**
  String get store_row_available;

  /// No description provided for @store_warning_redeem.
  ///
  /// In zh, this message translates to:
  /// **'提交后需家长核销，核销通过才会扣除阳光。'**
  String get store_warning_redeem;

  /// No description provided for @store_confirm_ok.
  ///
  /// In zh, this message translates to:
  /// **'确认兑换'**
  String get store_confirm_ok;

  /// No description provided for @store_confirm_think.
  ///
  /// In zh, this message translates to:
  /// **'再想想'**
  String get store_confirm_think;

  /// No description provided for @store_result_verified.
  ///
  /// In zh, this message translates to:
  /// **'兑换成功！阳光已扣除'**
  String get store_result_verified;

  /// No description provided for @store_result_cooldown.
  ///
  /// In zh, this message translates to:
  /// **'本周已领过啦'**
  String get store_result_cooldown;

  /// No description provided for @store_result_no_balance.
  ///
  /// In zh, this message translates to:
  /// **'阳光不足，再去专注赚一些吧'**
  String get store_result_no_balance;

  /// No description provided for @store_result_pool_full.
  ///
  /// In zh, this message translates to:
  /// **'本周额度已满，下周再来吧'**
  String get store_result_pool_full;

  /// No description provided for @store_pending_feedback.
  ///
  /// In zh, this message translates to:
  /// **'已提交，等家长确认哦～'**
  String get store_pending_feedback;

  /// No description provided for @store_pending_pill.
  ///
  /// In zh, this message translates to:
  /// **'待核销 {count}'**
  String store_pending_pill(int count);

  /// No description provided for @store_celebration_text.
  ///
  /// In zh, this message translates to:
  /// **'兑换成功！\n阳光已扣除'**
  String get store_celebration_text;

  /// No description provided for @task_checkin_failed.
  ///
  /// In zh, this message translates to:
  /// **'打卡失败：{error}'**
  String task_checkin_failed(Object error);

  /// No description provided for @task_feedback_pending.
  ///
  /// In zh, this message translates to:
  /// **'已经告诉爸爸妈妈啦，等他们确认就发阳光 🌻'**
  String get task_feedback_pending;

  /// No description provided for @task_feedback_cap.
  ///
  /// In zh, this message translates to:
  /// **'今天的成长奖励已经拿满 {cap} 啦，明天再来'**
  String task_feedback_cap(int cap);

  /// No description provided for @task_feedback_capped.
  ///
  /// In zh, this message translates to:
  /// **'太棒了！+{granted} 阳光（今日成长奖励已达上限，本次只到账 {granted}）'**
  String task_feedback_capped(Object granted);

  /// No description provided for @task_feedback_granted.
  ///
  /// In zh, this message translates to:
  /// **'太棒了！+{granted} 阳光'**
  String task_feedback_granted(Object granted);

  /// No description provided for @task_perfect_title.
  ///
  /// In zh, this message translates to:
  /// **'🌻 今日成长项全部完成！'**
  String get task_perfect_title;

  /// No description provided for @task_perfect_footer.
  ///
  /// In zh, this message translates to:
  /// **'你今天把全部成长项都做完啦，获得「完美日」标记！'**
  String get task_perfect_footer;

  /// No description provided for @task_perfect_ok.
  ///
  /// In zh, this message translates to:
  /// **'太棒啦'**
  String get task_perfect_ok;

  /// No description provided for @task_empty_hint.
  ///
  /// In zh, this message translates to:
  /// **'今天没有成长项，去玩吧 🌻'**
  String get task_empty_hint;

  /// No description provided for @task_progress_title.
  ///
  /// In zh, this message translates to:
  /// **'今日成长'**
  String get task_progress_title;

  /// No description provided for @task_weekly_more.
  ///
  /// In zh, this message translates to:
  /// **'· 另有每周 {count} 项'**
  String task_weekly_more(int count);

  /// No description provided for @task_badge_daily.
  ///
  /// In zh, this message translates to:
  /// **'每日'**
  String get task_badge_daily;

  /// No description provided for @task_badge_weekly.
  ///
  /// In zh, this message translates to:
  /// **'每周'**
  String get task_badge_weekly;

  /// No description provided for @task_info_focus.
  ///
  /// In zh, this message translates to:
  /// **'{subject} · 需专注 · +{reward} ☀'**
  String task_info_focus(Object subject, int reward);

  /// No description provided for @task_info_plain.
  ///
  /// In zh, this message translates to:
  /// **'{subject} · +{reward} ☀'**
  String task_info_plain(Object subject, int reward);

  /// No description provided for @task_status_waiting.
  ///
  /// In zh, this message translates to:
  /// **'等家长确认'**
  String get task_status_waiting;

  /// No description provided for @task_status_done_focus.
  ///
  /// In zh, this message translates to:
  /// **'已完成'**
  String get task_status_done_focus;

  /// No description provided for @task_status_done.
  ///
  /// In zh, this message translates to:
  /// **'已做到'**
  String get task_status_done;

  /// No description provided for @child_task_partial_note.
  ///
  /// In zh, this message translates to:
  /// **'实际 {minutes} 分钟 · 完成度 {percent}%'**
  String child_task_partial_note(int minutes, int percent);

  /// No description provided for @task_action_do.
  ///
  /// In zh, this message translates to:
  /// **'我做'**
  String get task_action_do;

  /// No description provided for @task_action_do2.
  ///
  /// In zh, this message translates to:
  /// **'到了'**
  String get task_action_do2;

  /// No description provided for @task_action_focus.
  ///
  /// In zh, this message translates to:
  /// **'去专注'**
  String get task_action_focus;

  /// No description provided for @task_focus_minutes.
  ///
  /// In zh, this message translates to:
  /// **'{count}分钟'**
  String task_focus_minutes(int count);

  /// No description provided for @task_focus_confirm_title.
  ///
  /// In zh, this message translates to:
  /// **'进入专注？'**
  String get task_focus_confirm_title;

  /// No description provided for @task_focus_confirm_message.
  ///
  /// In zh, this message translates to:
  /// **'将开始 {count} 分钟专注，专注期间会静音通知，开始后请尽量不离开。'**
  String task_focus_confirm_message(int count);

  /// No description provided for @task_checkin_confirm_title.
  ///
  /// In zh, this message translates to:
  /// **'提交打卡？'**
  String get task_checkin_confirm_title;

  /// No description provided for @task_checkin_confirm_message.
  ///
  /// In zh, this message translates to:
  /// **'确认做完了就提交给爸爸妈妈吧，等他们确认后就能收到阳光啦。'**
  String get task_checkin_confirm_message;

  /// No description provided for @task_checkin_confirm_ok.
  ///
  /// In zh, this message translates to:
  /// **'提交'**
  String get task_checkin_confirm_ok;

  /// No description provided for @profile_balance_line.
  ///
  /// In zh, this message translates to:
  /// **'我的阳光：{count}'**
  String profile_balance_line(int count);

  /// No description provided for @profile_source_label.
  ///
  /// In zh, this message translates to:
  /// **'来源'**
  String get profile_source_label;

  /// No description provided for @profile_achievements_title.
  ///
  /// In zh, this message translates to:
  /// **'累计成就'**
  String get profile_achievements_title;

  /// No description provided for @profile_stat_focus_minutes.
  ///
  /// In zh, this message translates to:
  /// **'累计专注时长'**
  String get profile_stat_focus_minutes;

  /// No description provided for @profile_value_minutes.
  ///
  /// In zh, this message translates to:
  /// **'{count} 分钟'**
  String profile_value_minutes(int count);

  /// No description provided for @profile_stat_sessions.
  ///
  /// In zh, this message translates to:
  /// **'累计专注次数'**
  String get profile_stat_sessions;

  /// No description provided for @profile_value_times.
  ///
  /// In zh, this message translates to:
  /// **'{count} 次'**
  String profile_value_times(int count);

  /// No description provided for @profile_stat_valid_days.
  ///
  /// In zh, this message translates to:
  /// **'累计有效专注天数'**
  String get profile_stat_valid_days;

  /// No description provided for @profile_value_days.
  ///
  /// In zh, this message translates to:
  /// **'{count} 天'**
  String profile_value_days(int count);

  /// No description provided for @profile_stat_checkins.
  ///
  /// In zh, this message translates to:
  /// **'累计成长打卡'**
  String get profile_stat_checkins;

  /// No description provided for @profile_stat_bloomed.
  ///
  /// In zh, this message translates to:
  /// **'累计开花植物'**
  String get profile_stat_bloomed;

  /// No description provided for @profile_value_plants.
  ///
  /// In zh, this message translates to:
  /// **'{count} 株'**
  String profile_value_plants(int count);

  /// No description provided for @profile_stat_eyecare.
  ///
  /// In zh, this message translates to:
  /// **'累计护眼'**
  String get profile_stat_eyecare;

  /// No description provided for @profile_garden_stats_title.
  ///
  /// In zh, this message translates to:
  /// **'花园统计'**
  String get profile_garden_stats_title;

  /// No description provided for @profile_stat_water.
  ///
  /// In zh, this message translates to:
  /// **'浇水'**
  String get profile_stat_water;

  /// No description provided for @profile_stat_fertilize.
  ///
  /// In zh, this message translates to:
  /// **'施肥'**
  String get profile_stat_fertilize;

  /// No description provided for @profile_stat_weed.
  ///
  /// In zh, this message translates to:
  /// **'除草'**
  String get profile_stat_weed;

  /// No description provided for @profile_stat_pest.
  ///
  /// In zh, this message translates to:
  /// **'除虫'**
  String get profile_stat_pest;

  /// No description provided for @profile_stat_guard.
  ///
  /// In zh, this message translates to:
  /// **'花园守卫'**
  String get profile_stat_guard;

  /// No description provided for @hist_title.
  ///
  /// In zh, this message translates to:
  /// **'阳光来源记录'**
  String get hist_title;

  /// No description provided for @hist_empty_hint.
  ///
  /// In zh, this message translates to:
  /// **'还没有阳光记录哦 🌻'**
  String get hist_empty_hint;

  /// No description provided for @hist_balance_label.
  ///
  /// In zh, this message translates to:
  /// **'当前拥有阳光'**
  String get hist_balance_label;

  /// No description provided for @hist_other.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get hist_other;

  /// No description provided for @hist_subtitle.
  ///
  /// In zh, this message translates to:
  /// **'{time} · 余额 {balance} ☀'**
  String hist_subtitle(Object time, int balance);

  /// No description provided for @card_stage_seed.
  ///
  /// In zh, this message translates to:
  /// **'种子'**
  String get card_stage_seed;

  /// No description provided for @card_stage_sprout.
  ///
  /// In zh, this message translates to:
  /// **'幼苗'**
  String get card_stage_sprout;

  /// No description provided for @card_stage_adult.
  ///
  /// In zh, this message translates to:
  /// **'成株'**
  String get card_stage_adult;

  /// No description provided for @card_status_growing.
  ///
  /// In zh, this message translates to:
  /// **'成长中'**
  String get card_status_growing;

  /// No description provided for @card_status_bloomed.
  ///
  /// In zh, this message translates to:
  /// **'已开花 🌻'**
  String get card_status_bloomed;

  /// No description provided for @card_status_wilting.
  ///
  /// In zh, this message translates to:
  /// **'枯萎中（快救回！）'**
  String get card_status_wilting;

  /// No description provided for @card_status_dead.
  ///
  /// In zh, this message translates to:
  /// **'已枯萎'**
  String get card_status_dead;

  /// No description provided for @card_mood_happy.
  ///
  /// In zh, this message translates to:
  /// **'😊 今天有专注，我很开心'**
  String get card_mood_happy;

  /// No description provided for @card_mood_calm.
  ///
  /// In zh, this message translates to:
  /// **'😌 状态平稳'**
  String get card_mood_calm;

  /// No description provided for @card_mood_thirsty.
  ///
  /// In zh, this message translates to:
  /// **'🥵 有点口渴，该浇水啦'**
  String get card_mood_thirsty;

  /// No description provided for @card_hint_bloomed.
  ///
  /// In zh, this message translates to:
  /// **'已开花 🌻 每天养护，明天晨露阳光满额'**
  String get card_hint_bloomed;

  /// No description provided for @card_hint_next_soon.
  ///
  /// In zh, this message translates to:
  /// **'即将进入下一阶段…'**
  String get card_hint_next_soon;

  /// No description provided for @card_hint_progress.
  ///
  /// In zh, this message translates to:
  /// **'本阶段成长 {percent}%'**
  String card_hint_progress(int percent);

  /// No description provided for @card_hint_grow_days.
  ///
  /// In zh, this message translates to:
  /// **'每天按时养护，还需约 {days} 天长成'**
  String card_hint_grow_days(int days);

  /// No description provided for @card_hint_bloom_left.
  ///
  /// In zh, this message translates to:
  /// **'花期剩余 {days} 天'**
  String card_hint_bloom_left(Object days);

  /// No description provided for @card_action_shovel.
  ///
  /// In zh, this message translates to:
  /// **'铲除'**
  String get card_action_shovel;

  /// No description provided for @card_action_clear.
  ///
  /// In zh, this message translates to:
  /// **'铲除回收'**
  String get card_action_clear;

  /// No description provided for @card_action_water.
  ///
  /// In zh, this message translates to:
  /// **'浇水'**
  String get card_action_water;

  /// No description provided for @card_action_water_gain.
  ///
  /// In zh, this message translates to:
  /// **'浇水 +{gain}%'**
  String card_action_water_gain(Object gain);

  /// No description provided for @card_action_fertilize.
  ///
  /// In zh, this message translates to:
  /// **'施肥'**
  String get card_action_fertilize;

  /// No description provided for @card_action_fertilize_gain.
  ///
  /// In zh, this message translates to:
  /// **'施肥 +{gain}%'**
  String card_action_fertilize_gain(Object gain);

  /// No description provided for @card_quota_left.
  ///
  /// In zh, this message translates to:
  /// **'今日剩余：浇水 {water}/{waterMax} 次 · 施肥 {fert}/{fertMax} 次'**
  String card_quota_left(int water, int waterMax, int fert, int fertMax);

  /// No description provided for @card_wilt_easy.
  ///
  /// In zh, this message translates to:
  /// **'浇水 1 次即可救回'**
  String get card_wilt_easy;

  /// No description provided for @card_wilt_hard.
  ///
  /// In zh, this message translates to:
  /// **'需浇水 {water} 次 + 施肥 {fert} 次才能救回'**
  String card_wilt_hard(int water, int fert);

  /// No description provided for @care_shovel_title.
  ///
  /// In zh, this message translates to:
  /// **'要铲除「{name}」吗？'**
  String care_shovel_title(Object name);

  /// No description provided for @care_this_plant.
  ///
  /// In zh, this message translates to:
  /// **'这株植物'**
  String get care_this_plant;

  /// No description provided for @care_shovel_warning.
  ///
  /// In zh, this message translates to:
  /// **'铲除后这株植物会消失。'**
  String get care_shovel_warning;

  /// No description provided for @care_row_refund.
  ///
  /// In zh, this message translates to:
  /// **'返还种植阳光'**
  String get care_row_refund;

  /// No description provided for @care_note_no_refund_water.
  ///
  /// In zh, this message translates to:
  /// **'浇水施肥的阳光不返还'**
  String get care_note_no_refund_water;

  /// No description provided for @care_note_no_refund.
  ///
  /// In zh, this message translates to:
  /// **'本次铲除不返还阳光'**
  String get care_note_no_refund;

  /// No description provided for @care_confirm_shovel.
  ///
  /// In zh, this message translates to:
  /// **'确定铲除'**
  String get care_confirm_shovel;

  /// No description provided for @care_gone_hint.
  ///
  /// In zh, this message translates to:
  /// **'这株植物已经不在花园里啦'**
  String get care_gone_hint;

  /// No description provided for @care_footer_hint.
  ///
  /// In zh, this message translates to:
  /// **'植物也会随时间自然生长，按时养护才能早点开花 🌻\n盛开后每天浇 1 次水或施 1 次肥，第二天晨露阳光才是满额 🌻\n（忘了也会掉落，只是阳光减半 —— 不会一点都没有）'**
  String get care_footer_hint;

  /// No description provided for @plant_confirm_title.
  ///
  /// In zh, this message translates to:
  /// **'要种下{name}吗？'**
  String plant_confirm_title(Object name);

  /// No description provided for @plant_confirm_ok.
  ///
  /// In zh, this message translates to:
  /// **'确定种植'**
  String get plant_confirm_ok;

  /// No description provided for @pot_tooltip_weed.
  ///
  /// In zh, this message translates to:
  /// **'有杂草，点我拔掉 +{count} ☀'**
  String pot_tooltip_weed(int count);

  /// No description provided for @pot_tooltip_pest.
  ///
  /// In zh, this message translates to:
  /// **'有害虫，点我除掉 +{count} ☀'**
  String pot_tooltip_pest(int count);

  /// No description provided for @pot_label_bloomed.
  ///
  /// In zh, this message translates to:
  /// **'{name} · 开花'**
  String pot_label_bloomed(Object name);

  /// No description provided for @pot_label_wilting.
  ///
  /// In zh, this message translates to:
  /// **'{name} · 快救回'**
  String pot_label_wilting(Object name);

  /// No description provided for @pot_label_dead.
  ///
  /// In zh, this message translates to:
  /// **'{name} · 已枯萎'**
  String pot_label_dead(Object name);

  /// No description provided for @pot_label_locked.
  ///
  /// In zh, this message translates to:
  /// **'需解锁'**
  String get pot_label_locked;

  /// No description provided for @pot_label_expand.
  ///
  /// In zh, this message translates to:
  /// **'加盆 · {cost}☀'**
  String pot_label_expand(int cost);

  /// No description provided for @pot_label_shortfall.
  ///
  /// In zh, this message translates to:
  /// **'还差 {count}☀'**
  String pot_label_shortfall(int count);

  /// No description provided for @ghelp_title.
  ///
  /// In zh, this message translates to:
  /// **'玩法说明'**
  String get ghelp_title;

  /// No description provided for @garden_sign_label.
  ///
  /// In zh, this message translates to:
  /// **'玩法'**
  String get garden_sign_label;

  /// No description provided for @ghelp_earn_title.
  ///
  /// In zh, this message translates to:
  /// **'怎么挣阳光'**
  String get ghelp_earn_title;

  /// No description provided for @ghelp_earn_detail.
  ///
  /// In zh, this message translates to:
  /// **'白天专注就能挣阳光：每分钟 +{perMinute} ☀；\n完成成长任务打卡，还能获得额外的阳光（按专注时长算）；\n认真做完护眼休息，也有 +{eyeCare} ☀。'**
  String ghelp_earn_detail(int perMinute, int eyeCare);

  /// No description provided for @ghelp_use_title.
  ///
  /// In zh, this message translates to:
  /// **'阳光能干什么'**
  String get ghelp_use_title;

  /// No description provided for @ghelp_use_detail.
  ///
  /// In zh, this message translates to:
  /// **'在花园种植物（点空花盆选一株）：普通植物花 {sunCost} ☀ 或 {fragmentCost} 片碎片；\n给植物浇水 {waterCost} ☀/次起、施肥 {fertCost} ☀/次起；\n不要的植物铲掉，能拿回一半阳光；\n也可以去「商店」兑换喜欢的奖励。'**
  String ghelp_use_detail(
      int sunCost, int fragmentCost, int waterCost, int fertCost);

  /// No description provided for @ghelp_grow_title.
  ///
  /// In zh, this message translates to:
  /// **'植物怎么长大'**
  String get ghelp_grow_title;

  /// No description provided for @ghelp_grow_detail.
  ///
  /// In zh, this message translates to:
  /// **'不照顾也会随时间自己长大；浇水 +{waterGain}%、施肥 +{fertGain}% 长得更快\n（花谢后重新养时增量会小一些，看按钮上的实际数字；\n每天最多浇 {waterMax} 次、施 {fertMax} 次，两次浇水要隔 {interval} 分钟）；\n进度养满就开花，开满 {bloomDays} 天后花谢，再养满又能再开 🌻'**
  String ghelp_grow_detail(int waterGain, int fertGain, int waterMax,
      int fertMax, int interval, int bloomDays);

  /// No description provided for @ghelp_wilt_title.
  ///
  /// In zh, this message translates to:
  /// **'别让植物枯萎'**
  String get ghelp_wilt_title;

  /// No description provided for @ghelp_wilt_detail.
  ///
  /// In zh, this message translates to:
  /// **'浇水或施肥能刷新计时；{wiltDays} 天没浇水就会枯萎，\n枯萎后再拖 {deathDays} 天就会枯死；枯萎了也别怕，\n{hardDays} 天内浇浇水就能救回来，拖久了要多浇 {hardWater} 次、\n再施 {hardFert} 次肥。记得常来看看它 🌱'**
  String ghelp_wilt_detail(
      int wiltDays, int deathDays, int hardDays, int hardWater, int hardFert);

  /// No description provided for @ghelp_task_title.
  ///
  /// In zh, this message translates to:
  /// **'任务打卡与家长核销'**
  String get ghelp_task_title;

  /// No description provided for @ghelp_task_detail.
  ///
  /// In zh, this message translates to:
  /// **'成长任务有两种：\n「开始专注」的任务，达标后自动结算阳光；\n提前结束时，会按实际专注的时间发一部分阳光，也算完成；\n「我做到了」的任务，先记成「等家长确认」，\n爸爸妈妈核销通过后，阳光才真正到账。'**
  String get ghelp_task_detail;

  /// No description provided for @ghelp_bloom_title.
  ///
  /// In zh, this message translates to:
  /// **'开花的小惊喜'**
  String get ghelp_bloom_title;

  /// No description provided for @ghelp_bloom_detail.
  ///
  /// In zh, this message translates to:
  /// **'开花瞬间就有惊喜：至少 +{instantSun} ☀，还可能掉大额阳光、\n精品碎片或本物种的种子；\n花期内每天早上都会掉一份晨露奖励，\n前一天浇过水或施过肥就拿得更多，记得来收 🌸'**
  String ghelp_bloom_detail(int instantSun);

  /// No description provided for @ghelp_weed_title.
  ///
  /// In zh, this message translates to:
  /// **'杂草和害虫'**
  String get ghelp_weed_title;

  /// No description provided for @ghelp_weed_detail.
  ///
  /// In zh, this message translates to:
  /// **'花园里偶尔会长杂草、来小害虫（空花盆也会长草长虫），点一点就能除掉；\n除草 +{weedReward} ☀、除虫 +{pestReward} ☀，除完花园更清爽。'**
  String ghelp_weed_detail(int weedReward, int pestReward);

  /// No description provided for @ghelp_seed_title.
  ///
  /// In zh, this message translates to:
  /// **'种子和碎片'**
  String get ghelp_seed_title;

  /// No description provided for @ghelp_seed_detail.
  ///
  /// In zh, this message translates to:
  /// **'开花还会掉本物种的种子和精品碎片：\n种子可以在种下时直接当「钱」用，重复的会自动变成碎片；\n精英植物要攒 {fragmentPremium} 片碎片才能种。'**
  String ghelp_seed_detail(int fragmentPremium);

  /// No description provided for @ghelp_capacity_title.
  ///
  /// In zh, this message translates to:
  /// **'花园容量'**
  String get ghelp_capacity_title;

  /// No description provided for @ghelp_capacity_detail.
  ///
  /// In zh, this message translates to:
  /// **'{capacity} / {max} 盆'**
  String ghelp_capacity_detail(int capacity, int max);

  /// No description provided for @ghelp_expand_title.
  ///
  /// In zh, this message translates to:
  /// **'扩容'**
  String get ghelp_expand_title;

  /// No description provided for @ghelp_expand_detail.
  ///
  /// In zh, this message translates to:
  /// **'点「+」格，花 {cost} ☀ 可以多一个花盆（上限 {max} 盆）'**
  String ghelp_expand_detail(int cost, int max);

  /// No description provided for @prd_pending_reminder.
  ///
  /// In zh, this message translates to:
  /// **'这次的阳光奖励还在等你确认哦～'**
  String get prd_pending_reminder;

  /// No description provided for @prd_avatar_locked_hint.
  ///
  /// In zh, this message translates to:
  /// **'种下这种植物后可以选它当头像'**
  String get prd_avatar_locked_hint;

  /// No description provided for @prd_eyecare_not_skippable.
  ///
  /// In zh, this message translates to:
  /// **'不可跳过，请爱护眼睛'**
  String get prd_eyecare_not_skippable;

  /// No description provided for @prd_eyecare_finish.
  ///
  /// In zh, this message translates to:
  /// **'跳过护眼休息'**
  String get prd_eyecare_finish;

  /// No description provided for @prd_eyecare_early_title.
  ///
  /// In zh, this message translates to:
  /// **'还没休息完就结束吗？'**
  String get prd_eyecare_early_title;

  /// No description provided for @prd_eyecare_early_body.
  ///
  /// In zh, this message translates to:
  /// **'护眼还没做完，现在结束就没有小阳光奖励哦。小眼睛要多休息才会亮晶晶，再坚持一下吧！'**
  String get prd_eyecare_early_body;

  /// No description provided for @prd_eyecare_early_stay.
  ///
  /// In zh, this message translates to:
  /// **'再休息一会儿'**
  String get prd_eyecare_early_stay;

  /// No description provided for @prd_eyecare_early_quit.
  ///
  /// In zh, this message translates to:
  /// **'确定结束'**
  String get prd_eyecare_early_quit;

  /// No description provided for @prd_level_locked_title.
  ///
  /// In zh, this message translates to:
  /// **'尚未解锁称号'**
  String get prd_level_locked_title;

  /// No description provided for @prd_level_detail_ok.
  ///
  /// In zh, this message translates to:
  /// **'知道了'**
  String get prd_level_detail_ok;

  /// No description provided for @prd_premium_upsell_hint.
  ///
  /// In zh, this message translates to:
  /// **'请升级到完整版本功能'**
  String get prd_premium_upsell_hint;

  /// No description provided for @fx_level_up_title.
  ///
  /// In zh, this message translates to:
  /// **'解锁新称号！'**
  String get fx_level_up_title;

  /// No description provided for @fx_level_up_level_title.
  ///
  /// In zh, this message translates to:
  /// **'升级啦！'**
  String get fx_level_up_level_title;

  /// No description provided for @fx_level_up_multi.
  ///
  /// In zh, this message translates to:
  /// **'连升 {n} 个称号！'**
  String fx_level_up_multi(int n);

  /// No description provided for @fx_level_up_level_multi.
  ///
  /// In zh, this message translates to:
  /// **'连升 {n} 级！'**
  String fx_level_up_level_multi(int n);

  /// No description provided for @fx_level_up_perk.
  ///
  /// In zh, this message translates to:
  /// **'本称号专属：{text}'**
  String fx_level_up_perk(Object text);

  /// No description provided for @fx_level_up_perk_locked.
  ///
  /// In zh, this message translates to:
  /// **' · 🔒付费解锁'**
  String get fx_level_up_perk_locked;

  /// No description provided for @shared_edit.
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get shared_edit;

  /// No description provided for @shared_delete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get shared_delete;

  /// No description provided for @parent_home_title.
  ///
  /// In zh, this message translates to:
  /// **'家长天地'**
  String get parent_home_title;

  /// No description provided for @parent_home_back_tooltip.
  ///
  /// In zh, this message translates to:
  /// **'返回孩子端'**
  String get parent_home_back_tooltip;

  /// No description provided for @parent_home_tab_today.
  ///
  /// In zh, this message translates to:
  /// **'今日'**
  String get parent_home_tab_today;

  /// No description provided for @parent_home_tab_reward.
  ///
  /// In zh, this message translates to:
  /// **'奖励'**
  String get parent_home_tab_reward;

  /// No description provided for @parent_home_tab_growth.
  ///
  /// In zh, this message translates to:
  /// **'成长'**
  String get parent_home_tab_growth;

  /// No description provided for @parent_home_tab_history.
  ///
  /// In zh, this message translates to:
  /// **'记录'**
  String get parent_home_tab_history;

  /// No description provided for @parent_home_tab_settings.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get parent_home_tab_settings;

  /// No description provided for @parent_login_enter_pin.
  ///
  /// In zh, this message translates to:
  /// **'请输入家长 PIN'**
  String get parent_login_enter_pin;

  /// No description provided for @parent_login_setup_pin.
  ///
  /// In zh, this message translates to:
  /// **'首次进入，请设置家长 PIN'**
  String get parent_login_setup_pin;

  /// No description provided for @parent_login_btn_enter.
  ///
  /// In zh, this message translates to:
  /// **'进入'**
  String get parent_login_btn_enter;

  /// No description provided for @parent_login_btn_setup.
  ///
  /// In zh, this message translates to:
  /// **'设置并进入'**
  String get parent_login_btn_setup;

  /// No description provided for @parent_login_err_short.
  ///
  /// In zh, this message translates to:
  /// **'PIN 至少 4 位'**
  String get parent_login_err_short;

  /// No description provided for @parent_login_err_wrong.
  ///
  /// In zh, this message translates to:
  /// **'PIN 不正确'**
  String get parent_login_err_wrong;

  /// No description provided for @parent_delete_title.
  ///
  /// In zh, this message translates to:
  /// **'删除入口'**
  String get parent_delete_title;

  /// No description provided for @parent_delete_right_title.
  ///
  /// In zh, this message translates to:
  /// **'数据删除权（§10.4 C5）'**
  String get parent_delete_right_title;

  /// No description provided for @parent_delete_right_body.
  ///
  /// In zh, this message translates to:
  /// **'你拥有删除全部本地数据的权利。删除后所有进度与设置将不可恢复。'**
  String get parent_delete_right_body;

  /// No description provided for @parent_delete_dlg_title.
  ///
  /// In zh, this message translates to:
  /// **'删除全部本地数据？'**
  String get parent_delete_dlg_title;

  /// No description provided for @parent_delete_dlg_body.
  ///
  /// In zh, this message translates to:
  /// **'此操作将永久删除：专注记录、阳光账本、植物、成长项、奖励模板、家长 PIN 与所有本地设置，且无法恢复。\n\n建议先「导出成册」留存（导出功能将在 V2 上线）。'**
  String get parent_delete_dlg_body;

  /// No description provided for @parent_delete_btn_ok.
  ///
  /// In zh, this message translates to:
  /// **'确认删除'**
  String get parent_delete_btn_ok;

  /// No description provided for @parent_delete_btn_export.
  ///
  /// In zh, this message translates to:
  /// **'导出成册（V2 上线）'**
  String get parent_delete_btn_export;

  /// No description provided for @parent_delete_export_snack.
  ///
  /// In zh, this message translates to:
  /// **'导出成册功能将在 V2 上线，请先截图留存'**
  String get parent_delete_export_snack;

  /// No description provided for @parent_delete_btn_all.
  ///
  /// In zh, this message translates to:
  /// **'删除全部本地数据'**
  String get parent_delete_btn_all;

  /// No description provided for @parent_delete_btn_deleting.
  ///
  /// In zh, this message translates to:
  /// **'删除中…'**
  String get parent_delete_btn_deleting;

  /// No description provided for @parent_delete_done_snack.
  ///
  /// In zh, this message translates to:
  /// **'已删除全部本地数据'**
  String get parent_delete_done_snack;

  /// No description provided for @parent_delete_fail_snack.
  ///
  /// In zh, this message translates to:
  /// **'删除失败：{error}'**
  String parent_delete_fail_snack(Object error);

  /// No description provided for @parent_today_unknown_reward.
  ///
  /// In zh, this message translates to:
  /// **'未知奖励'**
  String get parent_today_unknown_reward;

  /// No description provided for @parent_today_empty.
  ///
  /// In zh, this message translates to:
  /// **'暂无待确认奖励 🎉'**
  String get parent_today_empty;

  /// No description provided for @parent_today_pending_title.
  ///
  /// In zh, this message translates to:
  /// **'待确认的成长项'**
  String get parent_today_pending_title;

  /// No description provided for @parent_today_count.
  ///
  /// In zh, this message translates to:
  /// **'{count} 项'**
  String parent_today_count(int count);

  /// No description provided for @parent_today_deleted_task.
  ///
  /// In zh, this message translates to:
  /// **'（已删除的成长项）'**
  String get parent_today_deleted_task;

  /// No description provided for @parent_today_submitted_at.
  ///
  /// In zh, this message translates to:
  /// **'提交于 {time}'**
  String parent_today_submitted_at(Object time);

  /// No description provided for @parent_today_should_grant.
  ///
  /// In zh, this message translates to:
  /// **'应发 {sun} 阳光'**
  String parent_today_should_grant(String sun);

  /// No description provided for @parent_today_btn_confirm.
  ///
  /// In zh, this message translates to:
  /// **'确认发放'**
  String get parent_today_btn_confirm;

  /// No description provided for @parent_today_btn_reject.
  ///
  /// In zh, this message translates to:
  /// **'驳回'**
  String get parent_today_btn_reject;

  /// No description provided for @parent_today_reject_title.
  ///
  /// In zh, this message translates to:
  /// **'驳回这项成长？'**
  String get parent_today_reject_title;

  /// No description provided for @parent_today_reject_body.
  ///
  /// In zh, this message translates to:
  /// **'将不发放「{name}」的阳光。'**
  String parent_today_reject_body(String name);

  /// No description provided for @parent_today_reject_reason.
  ///
  /// In zh, this message translates to:
  /// **'理由（选填）'**
  String get parent_today_reject_reason;

  /// No description provided for @parent_today_reject_ok.
  ///
  /// In zh, this message translates to:
  /// **'确认驳回'**
  String get parent_today_reject_ok;

  /// No description provided for @parent_today_confirm_ok_snack.
  ///
  /// In zh, this message translates to:
  /// **'已确认发放，+{sun} 阳光 🌻{capped}'**
  String parent_today_confirm_ok_snack(String sun, String capped);

  /// No description provided for @parent_today_capped_note.
  ///
  /// In zh, this message translates to:
  /// **'（今日成长奖励已达上限，本次只到账 {sun} ☀）'**
  String parent_today_capped_note(String sun);

  /// No description provided for @parent_today_confirm_fail_snack.
  ///
  /// In zh, this message translates to:
  /// **'确认失败：{error}'**
  String parent_today_confirm_fail_snack(Object error);

  /// No description provided for @parent_today_rejected_snack.
  ///
  /// In zh, this message translates to:
  /// **'已驳回 🌞 这项不会发阳光'**
  String get parent_today_rejected_snack;

  /// No description provided for @parent_today_reject_fail_snack.
  ///
  /// In zh, this message translates to:
  /// **'驳回失败：{error}'**
  String parent_today_reject_fail_snack(Object error);

  /// No description provided for @parent_today_debug_cap_title.
  ///
  /// In zh, this message translates to:
  /// **'🧪 调试：跳过 30 分钟限时'**
  String get parent_today_debug_cap_title;

  /// No description provided for @parent_today_debug_cap_subtitle.
  ///
  /// In zh, this message translates to:
  /// **'调试期间默认开启（不进限时状态）；关闭后恢复防沉迷拦截。仅调试包可见。'**
  String get parent_today_debug_cap_subtitle;

  /// No description provided for @parent_today_debug_cap_on_snack.
  ///
  /// In zh, this message translates to:
  /// **'已跳过 30 分钟限时（调试）'**
  String get parent_today_debug_cap_on_snack;

  /// No description provided for @parent_today_debug_cap_off_snack.
  ///
  /// In zh, this message translates to:
  /// **'已恢复 30 分钟限时拦截'**
  String get parent_today_debug_cap_off_snack;

  /// No description provided for @parent_today_debug_save_fail_snack.
  ///
  /// In zh, this message translates to:
  /// **'保存失败，请重试'**
  String get parent_today_debug_save_fail_snack;

  /// No description provided for @parent_verify_cat_self_service.
  ///
  /// In zh, this message translates to:
  /// **'自服务'**
  String get parent_verify_cat_self_service;

  /// No description provided for @parent_verify_cat_parent_handled.
  ///
  /// In zh, this message translates to:
  /// **'家长经手'**
  String get parent_verify_cat_parent_handled;

  /// No description provided for @parent_verify_cost.
  ///
  /// In zh, this message translates to:
  /// **'{cost} 阳光'**
  String parent_verify_cost(int cost);

  /// No description provided for @parent_verify_meta.
  ///
  /// In zh, this message translates to:
  /// **'分类：{category} · 申请于 {time}'**
  String parent_verify_meta(String category, String time);

  /// No description provided for @parent_verify_queue_note.
  ///
  /// In zh, this message translates to:
  /// **'排队第 {pos} 位 · 下月自动释放'**
  String parent_verify_queue_note(Object pos);

  /// No description provided for @parent_verify_confirm_title.
  ///
  /// In zh, this message translates to:
  /// **'确认核销？'**
  String get parent_verify_confirm_title;

  /// No description provided for @parent_verify_confirm_body.
  ///
  /// In zh, this message translates to:
  /// **'确认为「{name}」核销 {cost} 阳光？\n核销后将立即从孩子阳光中扣除，且不可撤销。'**
  String parent_verify_confirm_body(String name, int cost);

  /// No description provided for @parent_verify_confirm_ok.
  ///
  /// In zh, this message translates to:
  /// **'确认核销'**
  String get parent_verify_confirm_ok;

  /// No description provided for @parent_verify_reject_title.
  ///
  /// In zh, this message translates to:
  /// **'确认拒绝？'**
  String get parent_verify_reject_title;

  /// No description provided for @parent_verify_reject_body.
  ///
  /// In zh, this message translates to:
  /// **'拒绝「{name}」（{cost} 阳光）后将不核销该奖励。\n待核销期间阳光从未被扣除，故孩子阳光不受影响。\n此操作不可撤销。'**
  String parent_verify_reject_body(String name, int cost);

  /// No description provided for @parent_verify_reject_ok.
  ///
  /// In zh, this message translates to:
  /// **'确认拒绝'**
  String get parent_verify_reject_ok;

  /// No description provided for @parent_verify_verified_snack.
  ///
  /// In zh, this message translates to:
  /// **'已确认兑换 🎉 阳光已扣除'**
  String get parent_verify_verified_snack;

  /// No description provided for @parent_verify_verify_fail_snack.
  ///
  /// In zh, this message translates to:
  /// **'核销失败：{error}'**
  String parent_verify_verify_fail_snack(Object error);

  /// No description provided for @parent_verify_rejected_snack.
  ///
  /// In zh, this message translates to:
  /// **'已拒绝该兑换 🌞 阳光未被扣除'**
  String get parent_verify_rejected_snack;

  /// No description provided for @parent_verify_reject_fail_snack.
  ///
  /// In zh, this message translates to:
  /// **'拒绝失败：{error}'**
  String parent_verify_reject_fail_snack(Object error);

  /// No description provided for @parent_verify_release_title.
  ///
  /// In zh, this message translates to:
  /// **'立即发放？'**
  String get parent_verify_release_title;

  /// No description provided for @parent_verify_release_body.
  ///
  /// In zh, this message translates to:
  /// **'确认为「{name}」立即发放 {cost} 阳光？\n将跳过排队等待，立即从孩子阳光中扣除。'**
  String parent_verify_release_body(String name, int cost);

  /// No description provided for @parent_verify_release_ok.
  ///
  /// In zh, this message translates to:
  /// **'立即发放'**
  String get parent_verify_release_ok;

  /// No description provided for @parent_verify_released_snack.
  ///
  /// In zh, this message translates to:
  /// **'已立即发放 🎉 阳光已扣除'**
  String get parent_verify_released_snack;

  /// No description provided for @parent_verify_release_state_fail_snack.
  ///
  /// In zh, this message translates to:
  /// **'无法立即发放：{error}'**
  String parent_verify_release_state_fail_snack(Object error);

  /// No description provided for @parent_verify_release_fail_snack.
  ///
  /// In zh, this message translates to:
  /// **'发放失败：{error}'**
  String parent_verify_release_fail_snack(Object error);

  /// No description provided for @parent_task_edit_title_new.
  ///
  /// In zh, this message translates to:
  /// **'新增成长项'**
  String get parent_task_edit_title_new;

  /// No description provided for @parent_task_edit_title_edit.
  ///
  /// In zh, this message translates to:
  /// **'编辑成长项'**
  String get parent_task_edit_title_edit;

  /// No description provided for @parent_task_edit_name_label.
  ///
  /// In zh, this message translates to:
  /// **'成长项名称'**
  String get parent_task_edit_name_label;

  /// No description provided for @parent_task_edit_subject_label.
  ///
  /// In zh, this message translates to:
  /// **'科目'**
  String get parent_task_edit_subject_label;

  /// No description provided for @parent_task_edit_subject_general.
  ///
  /// In zh, this message translates to:
  /// **'通用'**
  String get parent_task_edit_subject_general;

  /// No description provided for @parent_task_edit_subject_chinese.
  ///
  /// In zh, this message translates to:
  /// **'语文'**
  String get parent_task_edit_subject_chinese;

  /// No description provided for @parent_task_edit_subject_math.
  ///
  /// In zh, this message translates to:
  /// **'数学'**
  String get parent_task_edit_subject_math;

  /// No description provided for @parent_task_edit_subject_english.
  ///
  /// In zh, this message translates to:
  /// **'英语'**
  String get parent_task_edit_subject_english;

  /// No description provided for @parent_task_edit_subject_custom.
  ///
  /// In zh, this message translates to:
  /// **'自定义…'**
  String get parent_task_edit_subject_custom;

  /// No description provided for @parent_task_edit_custom_label.
  ///
  /// In zh, this message translates to:
  /// **'自定义科目名称'**
  String get parent_task_edit_custom_label;

  /// No description provided for @parent_task_edit_custom_hint.
  ///
  /// In zh, this message translates to:
  /// **'例如：科学 / 书法 / 编程'**
  String get parent_task_edit_custom_hint;

  /// No description provided for @parent_task_edit_category_label.
  ///
  /// In zh, this message translates to:
  /// **'分类'**
  String get parent_task_edit_category_label;

  /// No description provided for @parent_task_edit_link_title.
  ///
  /// In zh, this message translates to:
  /// **'专注联动（自动结算）'**
  String get parent_task_edit_link_title;

  /// No description provided for @parent_task_edit_link_subtitle.
  ///
  /// In zh, this message translates to:
  /// **'勾选后，孩子从这一项点「开始专注」，达标会自动完成并发放阳光，无需手动打卡。'**
  String get parent_task_edit_link_subtitle;

  /// No description provided for @parent_task_edit_min_focus_label.
  ///
  /// In zh, this message translates to:
  /// **'最少专注'**
  String get parent_task_edit_min_focus_label;

  /// No description provided for @parent_task_edit_minutes.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分钟'**
  String parent_task_edit_minutes(int minutes);

  /// No description provided for @parent_task_edit_reward_fixed.
  ///
  /// In zh, this message translates to:
  /// **'奖励固定 = 专注 {minutes} 分钟 × 40% = {cap} ☀（无需调整）'**
  String parent_task_edit_reward_fixed(int minutes, int cap);

  /// No description provided for @parent_task_edit_reward_label.
  ///
  /// In zh, this message translates to:
  /// **'阳光奖励'**
  String get parent_task_edit_reward_label;

  /// No description provided for @parent_task_edit_reward_slider.
  ///
  /// In zh, this message translates to:
  /// **'{reward} 阳光'**
  String parent_task_edit_reward_slider(int reward);

  /// No description provided for @parent_task_edit_reward_range.
  ///
  /// In zh, this message translates to:
  /// **'区间 {min}–{max} ☀（默认 {def}）'**
  String parent_task_edit_reward_range(int min, int max, int def);

  /// No description provided for @parent_task_edit_repeat_label.
  ///
  /// In zh, this message translates to:
  /// **'重复规则'**
  String get parent_task_edit_repeat_label;

  /// No description provided for @parent_task_edit_repeat_none.
  ///
  /// In zh, this message translates to:
  /// **'不重复'**
  String get parent_task_edit_repeat_none;

  /// No description provided for @parent_task_edit_repeat_daily.
  ///
  /// In zh, this message translates to:
  /// **'每天'**
  String get parent_task_edit_repeat_daily;

  /// No description provided for @parent_task_edit_repeat_weekly.
  ///
  /// In zh, this message translates to:
  /// **'每周'**
  String get parent_task_edit_repeat_weekly;

  /// No description provided for @parent_task_edit_err_name.
  ///
  /// In zh, this message translates to:
  /// **'请填写成长项名称'**
  String get parent_task_edit_err_name;

  /// No description provided for @parent_task_edit_err_reward.
  ///
  /// In zh, this message translates to:
  /// **'阳光奖励需在 {min}–{max} 之间'**
  String parent_task_edit_err_reward(int min, int max);

  /// No description provided for @parent_task_edit_err_subject.
  ///
  /// In zh, this message translates to:
  /// **'请填写自定义科目名称'**
  String get parent_task_edit_err_subject;

  /// No description provided for @parent_task_edit_err_save.
  ///
  /// In zh, this message translates to:
  /// **'保存失败：{error}'**
  String parent_task_edit_err_save(Object error);

  /// No description provided for @parent_task_edit_btn_save.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get parent_task_edit_btn_save;

  /// No description provided for @parent_task_config_title.
  ///
  /// In zh, this message translates to:
  /// **'成长配置'**
  String get parent_task_config_title;

  /// No description provided for @parent_task_wish_link.
  ///
  /// In zh, this message translates to:
  /// **'关联愿望（可选）'**
  String get parent_task_wish_link;

  /// No description provided for @parent_task_wish_link_none.
  ///
  /// In zh, this message translates to:
  /// **'不关联'**
  String get parent_task_wish_link_none;

  /// No description provided for @parent_task_config_list_title.
  ///
  /// In zh, this message translates to:
  /// **'成长任务'**
  String get parent_task_config_list_title;

  /// No description provided for @parent_task_config_empty.
  ///
  /// In zh, this message translates to:
  /// **'还没有成长项，点右上角「新增成长项」创建一个吧'**
  String get parent_task_config_empty;

  /// No description provided for @parent_task_config_delete_title.
  ///
  /// In zh, this message translates to:
  /// **'删除成长项？'**
  String get parent_task_config_delete_title;

  /// No description provided for @parent_task_config_delete_body.
  ///
  /// In zh, this message translates to:
  /// **'确定删除「{name}」？已生成的打卡记录会保留。'**
  String parent_task_config_delete_body(String name);

  /// No description provided for @parent_task_config_focus_pill.
  ///
  /// In zh, this message translates to:
  /// **'专注 {minutes} 分'**
  String parent_task_config_focus_pill(int minutes);

  /// No description provided for @parent_reward_templates_title.
  ///
  /// In zh, this message translates to:
  /// **'奖励模板'**
  String get parent_reward_templates_title;

  /// No description provided for @parent_reward_btn_add.
  ///
  /// In zh, this message translates to:
  /// **'新增奖励'**
  String get parent_reward_btn_add;

  /// No description provided for @parent_reward_quota_hint.
  ///
  /// In zh, this message translates to:
  /// **'{reason}，删除多余条目后即可新增'**
  String parent_reward_quota_hint(String reason);

  /// No description provided for @parent_reward_edit_hint.
  ///
  /// In zh, this message translates to:
  /// **'点按某条可编辑名称/价格/分类；右侧垃圾桶可删除。改动会同步到孩子端阳光商店。'**
  String get parent_reward_edit_hint;

  /// No description provided for @parent_reward_empty.
  ///
  /// In zh, this message translates to:
  /// **'暂无奖励模板，点「新增奖励」创建'**
  String get parent_reward_empty;

  /// No description provided for @parent_reward_delete_title.
  ///
  /// In zh, this message translates to:
  /// **'删除奖励'**
  String get parent_reward_delete_title;

  /// No description provided for @parent_reward_delete_body.
  ///
  /// In zh, this message translates to:
  /// **'确定删除「{name}」？孩子端阳光商店将不再展示该奖励。'**
  String parent_reward_delete_body(String name);

  /// No description provided for @parent_reward_edit_title_new.
  ///
  /// In zh, this message translates to:
  /// **'新增奖励'**
  String get parent_reward_edit_title_new;

  /// No description provided for @parent_reward_edit_title_edit.
  ///
  /// In zh, this message translates to:
  /// **'编辑奖励'**
  String get parent_reward_edit_title_edit;

  /// No description provided for @parent_reward_name_label.
  ///
  /// In zh, this message translates to:
  /// **'奖励名称'**
  String get parent_reward_name_label;

  /// No description provided for @parent_reward_err_required.
  ///
  /// In zh, this message translates to:
  /// **'必填'**
  String get parent_reward_err_required;

  /// No description provided for @parent_reward_cat_self_full.
  ///
  /// In zh, this message translates to:
  /// **'自服务（看电视/玩平板）'**
  String get parent_reward_cat_self_full;

  /// No description provided for @parent_reward_content_label.
  ///
  /// In zh, this message translates to:
  /// **'内容分类'**
  String get parent_reward_content_label;

  /// No description provided for @parent_reward_cost_label.
  ///
  /// In zh, this message translates to:
  /// **'阳光价格'**
  String get parent_reward_cost_label;

  /// No description provided for @parent_reward_err_positive.
  ///
  /// In zh, this message translates to:
  /// **'请输入正整数'**
  String get parent_reward_err_positive;

  /// No description provided for @parent_reward_freq_label.
  ///
  /// In zh, this message translates to:
  /// **'每周限领次数'**
  String get parent_reward_freq_label;

  /// No description provided for @parent_reward_err_nonneg.
  ///
  /// In zh, this message translates to:
  /// **'请输入非负整数'**
  String get parent_reward_err_nonneg;

  /// No description provided for @parent_reward_cooldown_label.
  ///
  /// In zh, this message translates to:
  /// **'冷却规则'**
  String get parent_reward_cooldown_label;

  /// No description provided for @parent_reward_cooldown_none.
  ///
  /// In zh, this message translates to:
  /// **'无冷却'**
  String get parent_reward_cooldown_none;

  /// No description provided for @parent_reward_cooldown_weekly.
  ///
  /// In zh, this message translates to:
  /// **'每周限领'**
  String get parent_reward_cooldown_weekly;

  /// No description provided for @parent_reward_cooldown_monthly.
  ///
  /// In zh, this message translates to:
  /// **'每月限领'**
  String get parent_reward_cooldown_monthly;

  /// No description provided for @parent_reward_pool_title.
  ///
  /// In zh, this message translates to:
  /// **'本周阳光预算'**
  String get parent_reward_pool_title;

  /// No description provided for @parent_reward_pool_unit.
  ///
  /// In zh, this message translates to:
  /// **'阳光'**
  String get parent_reward_pool_unit;

  /// No description provided for @parent_reward_pool_used_line.
  ///
  /// In zh, this message translates to:
  /// **'已用 {used} / 共 {budget} 阳光'**
  String parent_reward_pool_used_line(int used, int budget);

  /// No description provided for @parent_reward_pool_unlimited_line.
  ///
  /// In zh, this message translates to:
  /// **'本周不限额，已用 {used} 阳光（兑换只受阳光余额约束）'**
  String parent_reward_pool_unlimited_line(int used);

  /// No description provided for @parent_reward_pool_default_note.
  ///
  /// In zh, this message translates to:
  /// **'每周兑换额度默认值：低年级 {low}☀ · 中年级 {mid}☀ · 高年级{high}（兑换只受阳光余额约束）'**
  String parent_reward_pool_default_note(int low, int mid, String high);

  /// No description provided for @parent_reward_pool_load_failed.
  ///
  /// In zh, this message translates to:
  /// **'周阳光池加载失败：{error}'**
  String parent_reward_pool_load_failed(Object error);

  /// No description provided for @parent_settings_section_screentime.
  ///
  /// In zh, this message translates to:
  /// **'防沉迷与作息'**
  String get parent_settings_section_screentime;

  /// No description provided for @parent_settings_switch_quiet.
  ///
  /// In zh, this message translates to:
  /// **'免打扰模式'**
  String get parent_settings_switch_quiet;

  /// No description provided for @parent_settings_night_title.
  ///
  /// In zh, this message translates to:
  /// **'夜间边界'**
  String get parent_settings_night_title;

  /// No description provided for @parent_settings_night_subtitle.
  ///
  /// In zh, this message translates to:
  /// **'{time} 起进入夜间（夜锁生效时间）'**
  String parent_settings_night_subtitle(String time);

  /// No description provided for @parent_settings_daily_focus_cap.
  ///
  /// In zh, this message translates to:
  /// **'每日专注上限（分钟）'**
  String get parent_settings_daily_focus_cap;

  /// No description provided for @parent_settings_daily_app_cap.
  ///
  /// In zh, this message translates to:
  /// **'每日花园、商店使用时长（分钟）'**
  String get parent_settings_daily_app_cap;

  /// No description provided for @parent_settings_rest_after.
  ///
  /// In zh, this message translates to:
  /// **'每 N 次专注后休息'**
  String get parent_settings_rest_after;

  /// No description provided for @parent_settings_rest_minutes.
  ///
  /// In zh, this message translates to:
  /// **'休息时长（分钟）'**
  String get parent_settings_rest_minutes;

  /// No description provided for @parent_settings_section_eyecare.
  ///
  /// In zh, this message translates to:
  /// **'护眼休息'**
  String get parent_settings_section_eyecare;

  /// No description provided for @parent_settings_switch_eyecare.
  ///
  /// In zh, this message translates to:
  /// **'护眼提醒'**
  String get parent_settings_switch_eyecare;

  /// No description provided for @parent_settings_eyecare_subtitle.
  ///
  /// In zh, this message translates to:
  /// **'专注每满一定时间弹出护眼卡，帮孩子歇歇眼睛（固定 60 秒）'**
  String get parent_settings_eyecare_subtitle;

  /// No description provided for @parent_settings_eyecare_interval.
  ///
  /// In zh, this message translates to:
  /// **'护眼触发间隔（每 N 分钟）'**
  String get parent_settings_eyecare_interval;

  /// No description provided for @parent_settings_switch_eyecare_skip.
  ///
  /// In zh, this message translates to:
  /// **'允许孩子跳过护眼'**
  String get parent_settings_switch_eyecare_skip;

  /// No description provided for @parent_settings_eyecare_skip_subtitle.
  ///
  /// In zh, this message translates to:
  /// **'关掉后孩子只能完成休息，跳过按钮不生效'**
  String get parent_settings_eyecare_skip_subtitle;

  /// No description provided for @parent_settings_section_sound.
  ///
  /// In zh, this message translates to:
  /// **'环境与音效'**
  String get parent_settings_section_sound;

  /// No description provided for @parent_settings_switch_sound.
  ///
  /// In zh, this message translates to:
  /// **'收集阳光提示音'**
  String get parent_settings_switch_sound;

  /// No description provided for @parent_settings_switch_bgm.
  ///
  /// In zh, this message translates to:
  /// **'背景音乐'**
  String get parent_settings_switch_bgm;

  /// No description provided for @parent_settings_switch_dark.
  ///
  /// In zh, this message translates to:
  /// **'深色主题'**
  String get parent_settings_switch_dark;

  /// No description provided for @parent_settings_section_lock.
  ///
  /// In zh, this message translates to:
  /// **'家长锁与赠予'**
  String get parent_settings_section_lock;

  /// No description provided for @parent_settings_reset_pin.
  ///
  /// In zh, this message translates to:
  /// **'重设家长 PIN'**
  String get parent_settings_reset_pin;

  /// No description provided for @parent_settings_grant_title.
  ///
  /// In zh, this message translates to:
  /// **'赠予阳光'**
  String get parent_settings_grant_title;

  /// No description provided for @parent_settings_grant_subtitle.
  ///
  /// In zh, this message translates to:
  /// **'日上限 {daily} / 月上限 {monthly}'**
  String parent_settings_grant_subtitle(Object daily, Object monthly);

  /// No description provided for @parent_settings_section_data.
  ///
  /// In zh, this message translates to:
  /// **'数据与隐私'**
  String get parent_settings_section_data;

  /// No description provided for @parent_settings_entry_delete.
  ///
  /// In zh, this message translates to:
  /// **'删除入口'**
  String get parent_settings_entry_delete;

  /// No description provided for @parent_settings_entry_delete_sub.
  ///
  /// In zh, this message translates to:
  /// **'删除全部本地数据（§10.4 C5）'**
  String get parent_settings_entry_delete_sub;

  /// No description provided for @parent_settings_section_debug.
  ///
  /// In zh, this message translates to:
  /// **'调试（仅 Debug 构建）'**
  String get parent_settings_section_debug;

  /// No description provided for @parent_settings_pin_dlg_title.
  ///
  /// In zh, this message translates to:
  /// **'重设家长 PIN'**
  String get parent_settings_pin_dlg_title;

  /// No description provided for @parent_settings_pin_dlg_old.
  ///
  /// In zh, this message translates to:
  /// **'当前 PIN'**
  String get parent_settings_pin_dlg_old;

  /// No description provided for @parent_settings_pin_dlg_new.
  ///
  /// In zh, this message translates to:
  /// **'新 PIN（≥4 位）'**
  String get parent_settings_pin_dlg_new;

  /// No description provided for @parent_settings_pin_dlg_ok.
  ///
  /// In zh, this message translates to:
  /// **'重设'**
  String get parent_settings_pin_dlg_ok;

  /// No description provided for @parent_settings_pin_too_short_snack.
  ///
  /// In zh, this message translates to:
  /// **'新 PIN 至少 4 位'**
  String get parent_settings_pin_too_short_snack;

  /// No description provided for @parent_settings_pin_wrong_snack.
  ///
  /// In zh, this message translates to:
  /// **'当前 PIN 不正确'**
  String get parent_settings_pin_wrong_snack;

  /// No description provided for @parent_settings_pin_ok_snack.
  ///
  /// In zh, this message translates to:
  /// **'PIN 已重设'**
  String get parent_settings_pin_ok_snack;

  /// No description provided for @parent_settings_gift_dlg_title.
  ///
  /// In zh, this message translates to:
  /// **'赠予阳光'**
  String get parent_settings_gift_dlg_title;

  /// No description provided for @parent_settings_gift_daily_line.
  ///
  /// In zh, this message translates to:
  /// **'今日已赠 {given} / {daily} ☀，还可赠 {remain} ☀'**
  String parent_settings_gift_daily_line(int given, int daily, int remain);

  /// No description provided for @parent_settings_gift_monthly_line.
  ///
  /// In zh, this message translates to:
  /// **'本月已赠 {given} / {monthly} ☀，还可赠 {remain} ☀'**
  String parent_settings_gift_monthly_line(int given, int monthly, int remain);

  /// No description provided for @parent_settings_gift_amount_label.
  ///
  /// In zh, this message translates to:
  /// **'赠予数量'**
  String get parent_settings_gift_amount_label;

  /// No description provided for @parent_settings_gift_err_positive.
  ///
  /// In zh, this message translates to:
  /// **'请输入正数'**
  String get parent_settings_gift_err_positive;

  /// No description provided for @parent_settings_gift_err_over.
  ///
  /// In zh, this message translates to:
  /// **'最多可赠 {max} ☀（今日剩 {day} / 本月剩 {month}）'**
  String parent_settings_gift_err_over(int max, int day, int month);

  /// No description provided for @parent_settings_gift_btn.
  ///
  /// In zh, this message translates to:
  /// **'赠予'**
  String get parent_settings_gift_btn;

  /// No description provided for @parent_settings_gift_daily_cap_snack.
  ///
  /// In zh, this message translates to:
  /// **'今日赠予已达上限（{daily} ☀/天），明天再来'**
  String parent_settings_gift_daily_cap_snack(int daily);

  /// No description provided for @parent_settings_gift_monthly_cap_snack.
  ///
  /// In zh, this message translates to:
  /// **'本月赠予已达上限（{monthly} ☀/月）'**
  String parent_settings_gift_monthly_cap_snack(int monthly);

  /// No description provided for @parent_settings_gift_over_snack.
  ///
  /// In zh, this message translates to:
  /// **'超出赠予上限，未赠予（今日剩 {remain} ☀）'**
  String parent_settings_gift_over_snack(int remain);

  /// No description provided for @parent_settings_gift_ok_snack.
  ///
  /// In zh, this message translates to:
  /// **'已赠予 {amount} ☀，孩子端已到账（今日剩 {remain} ☀）'**
  String parent_settings_gift_ok_snack(int amount, int remain);

  /// No description provided for @parent_settings_debug_member_title.
  ///
  /// In zh, this message translates to:
  /// **'会员模式（仅调试）'**
  String get parent_settings_debug_member_title;

  /// No description provided for @parent_settings_debug_member_subtitle.
  ///
  /// In zh, this message translates to:
  /// **'打开即解锁全部付费功能；重启 App 后失效'**
  String get parent_settings_debug_member_subtitle;

  /// No description provided for @parent_profile_tier_low.
  ///
  /// In zh, this message translates to:
  /// **'低年级 · 8 岁及以下'**
  String get parent_profile_tier_low;

  /// No description provided for @parent_profile_tier_mid.
  ///
  /// In zh, this message translates to:
  /// **'中年级 · 9–12 岁'**
  String get parent_profile_tier_mid;

  /// No description provided for @parent_profile_tier_high.
  ///
  /// In zh, this message translates to:
  /// **'高年级 · 13 岁及以上'**
  String get parent_profile_tier_high;

  /// No description provided for @parent_profile_menu_edit.
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get parent_profile_menu_edit;

  /// No description provided for @parent_profile_menu_delete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get parent_profile_menu_delete;

  /// No description provided for @parent_profile_menu_create.
  ///
  /// In zh, this message translates to:
  /// **'新建孩子'**
  String get parent_profile_menu_create;

  /// No description provided for @parent_profile_toast_switched.
  ///
  /// In zh, this message translates to:
  /// **'已切换到「{name}」'**
  String parent_profile_toast_switched(String name);

  /// No description provided for @parent_profile_toast_added.
  ///
  /// In zh, this message translates to:
  /// **'已添加「{name}」'**
  String parent_profile_toast_added(String name);

  /// No description provided for @parent_profile_toast_updated.
  ///
  /// In zh, this message translates to:
  /// **'已更新「{name}」'**
  String parent_profile_toast_updated(String name);

  /// No description provided for @parent_profile_toast_deleted.
  ///
  /// In zh, this message translates to:
  /// **'已删除「{name}」'**
  String parent_profile_toast_deleted(String name);

  /// No description provided for @parent_profile_max_toast.
  ///
  /// In zh, this message translates to:
  /// **'最多支持 {count} 个孩子账户'**
  String parent_profile_max_toast(int count);

  /// No description provided for @parent_profile_min_toast.
  ///
  /// In zh, this message translates to:
  /// **'至少保留一个孩子档案'**
  String get parent_profile_min_toast;

  /// No description provided for @parent_profile_create_title.
  ///
  /// In zh, this message translates to:
  /// **'新建孩子'**
  String get parent_profile_create_title;

  /// No description provided for @parent_profile_edit_title.
  ///
  /// In zh, this message translates to:
  /// **'编辑孩子'**
  String get parent_profile_edit_title;

  /// No description provided for @parent_profile_name_label.
  ///
  /// In zh, this message translates to:
  /// **'孩子名字'**
  String get parent_profile_name_label;

  /// No description provided for @parent_profile_name_hint.
  ///
  /// In zh, this message translates to:
  /// **'比如：小向日葵'**
  String get parent_profile_name_hint;

  /// No description provided for @parent_profile_btn_create.
  ///
  /// In zh, this message translates to:
  /// **'创建'**
  String get parent_profile_btn_create;

  /// No description provided for @parent_profile_delete_title.
  ///
  /// In zh, this message translates to:
  /// **'删除「{name}」？'**
  String parent_profile_delete_title(String name);

  /// No description provided for @parent_profile_delete_body.
  ///
  /// In zh, this message translates to:
  /// **'删除后该孩子的档案设置将被移除，且无法恢复。'**
  String get parent_profile_delete_body;

  /// No description provided for @parent_profile_pin_label.
  ///
  /// In zh, this message translates to:
  /// **'家长 PIN'**
  String get parent_profile_pin_label;

  /// No description provided for @parent_profile_pin_err_empty.
  ///
  /// In zh, this message translates to:
  /// **'请输入家长 PIN'**
  String get parent_profile_pin_err_empty;

  /// No description provided for @parent_profile_pin_err_wrong.
  ///
  /// In zh, this message translates to:
  /// **'PIN 不正确，请重试'**
  String get parent_profile_pin_err_wrong;

  /// No description provided for @parent_history_seg_report.
  ///
  /// In zh, this message translates to:
  /// **'专注报告'**
  String get parent_history_seg_report;

  /// No description provided for @parent_history_seg_activity.
  ///
  /// In zh, this message translates to:
  /// **'任务与奖励'**
  String get parent_history_seg_activity;

  /// No description provided for @parent_hist_section_tasks.
  ///
  /// In zh, this message translates to:
  /// **'成长任务完成记录'**
  String get parent_hist_section_tasks;

  /// No description provided for @parent_hist_task_tail.
  ///
  /// In zh, this message translates to:
  /// **'共 {count} 次'**
  String parent_hist_task_tail(int count);

  /// No description provided for @parent_hist_empty_tasks.
  ///
  /// In zh, this message translates to:
  /// **'本期间还没有成长项完成记录'**
  String get parent_hist_empty_tasks;

  /// No description provided for @parent_hist_section_rewards.
  ///
  /// In zh, this message translates to:
  /// **'奖励兑换记录'**
  String get parent_hist_section_rewards;

  /// No description provided for @parent_hist_reward_tail.
  ///
  /// In zh, this message translates to:
  /// **'共 {count} 次 · 消耗 {cost} 阳光'**
  String parent_hist_reward_tail(int count, int cost);

  /// No description provided for @parent_hist_empty_rewards.
  ///
  /// In zh, this message translates to:
  /// **'本期间还没有奖励兑换记录'**
  String get parent_hist_empty_rewards;

  /// No description provided for @parent_hist_deleted_task.
  ///
  /// In zh, this message translates to:
  /// **'（已删除的成长项）'**
  String get parent_hist_deleted_task;

  /// No description provided for @parent_hist_deleted_reward.
  ///
  /// In zh, this message translates to:
  /// **'（已删除的奖励）'**
  String get parent_hist_deleted_reward;

  /// No description provided for @parent_hist_done_badge.
  ///
  /// In zh, this message translates to:
  /// **'完成 {count} 次'**
  String parent_hist_done_badge(int count);

  /// No description provided for @parent_hist_redeem_badge.
  ///
  /// In zh, this message translates to:
  /// **'兑换 {count} 次'**
  String parent_hist_redeem_badge(int count);

  /// No description provided for @parent_verify_partial_badge.
  ///
  /// In zh, this message translates to:
  /// **'部分完成 {percent}%'**
  String parent_verify_partial_badge(int percent);

  /// No description provided for @parent_hist_range_multi.
  ///
  /// In zh, this message translates to:
  /// **'首次 {first} ～ 最近 {last}'**
  String parent_hist_range_multi(String first, String last);

  /// No description provided for @parent_hist_cost_line.
  ///
  /// In zh, this message translates to:
  /// **'{range} · 消耗 {cost} 阳光'**
  String parent_hist_cost_line(String range, int cost);

  /// No description provided for @parent_hist_summary_done.
  ///
  /// In zh, this message translates to:
  /// **'本期完成成长项'**
  String get parent_hist_summary_done;

  /// No description provided for @parent_hist_summary_redeem.
  ///
  /// In zh, this message translates to:
  /// **'本期兑换奖励'**
  String get parent_hist_summary_redeem;

  /// No description provided for @parent_hist_summary_cost.
  ///
  /// In zh, this message translates to:
  /// **'本期消耗阳光'**
  String get parent_hist_summary_cost;

  /// No description provided for @parent_report_error_hint.
  ///
  /// In zh, this message translates to:
  /// **'报告生成失败，请下拉重试'**
  String get parent_report_error_hint;

  /// No description provided for @parent_report_period_day.
  ///
  /// In zh, this message translates to:
  /// **'日'**
  String get parent_report_period_day;

  /// No description provided for @parent_report_period_week.
  ///
  /// In zh, this message translates to:
  /// **'周'**
  String get parent_report_period_week;

  /// No description provided for @parent_report_period_month.
  ///
  /// In zh, this message translates to:
  /// **'月'**
  String get parent_report_period_month;

  /// No description provided for @parent_report_period_year.
  ///
  /// In zh, this message translates to:
  /// **'年'**
  String get parent_report_period_year;

  /// No description provided for @parent_report_prev_tooltip.
  ///
  /// In zh, this message translates to:
  /// **'上一期间'**
  String get parent_report_prev_tooltip;

  /// No description provided for @parent_report_next_tooltip.
  ///
  /// In zh, this message translates to:
  /// **'下一期间'**
  String get parent_report_next_tooltip;

  /// No description provided for @parent_report_hero_title.
  ///
  /// In zh, this message translates to:
  /// **'本期间专注'**
  String get parent_report_hero_title;

  /// No description provided for @parent_report_minutes.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分钟'**
  String parent_report_minutes(int minutes);

  /// No description provided for @parent_report_valid_days.
  ///
  /// In zh, this message translates to:
  /// **'有效专注日 {days} 天'**
  String parent_report_valid_days(int days);

  /// No description provided for @parent_report_avg_daily.
  ///
  /// In zh, this message translates to:
  /// **'平均每日 {minutes} 分钟'**
  String parent_report_avg_daily(int minutes);

  /// No description provided for @parent_report_trend_day.
  ///
  /// In zh, this message translates to:
  /// **'近 7 日专注分布'**
  String get parent_report_trend_day;

  /// No description provided for @parent_report_trend_week.
  ///
  /// In zh, this message translates to:
  /// **'本周专注分布'**
  String get parent_report_trend_week;

  /// No description provided for @parent_report_trend_month.
  ///
  /// In zh, this message translates to:
  /// **'本月专注分布（按周）'**
  String get parent_report_trend_month;

  /// No description provided for @parent_report_trend_year.
  ///
  /// In zh, this message translates to:
  /// **'本年专注分布（按月）'**
  String get parent_report_trend_year;

  /// No description provided for @parent_report_stability_title.
  ///
  /// In zh, this message translates to:
  /// **'专注稳定性 · 近 4 周'**
  String get parent_report_stability_title;

  /// No description provided for @parent_report_heatmap_title.
  ///
  /// In zh, this message translates to:
  /// **'专注热力图 · 近 1 年'**
  String get parent_report_heatmap_title;

  /// No description provided for @parent_report_eyecare_title.
  ///
  /// In zh, this message translates to:
  /// **'护眼统计'**
  String get parent_report_eyecare_title;

  /// No description provided for @parent_report_eyecare_loading.
  ///
  /// In zh, this message translates to:
  /// **'护眼统计读取中…'**
  String get parent_report_eyecare_loading;

  /// No description provided for @parent_report_trend_empty.
  ///
  /// In zh, this message translates to:
  /// **'本期间还没有专注记录。陪孩子完成一次 15 分钟专注，这里就会亮起来。'**
  String get parent_report_trend_empty;

  /// No description provided for @parent_report_label_today.
  ///
  /// In zh, this message translates to:
  /// **'今天 · {date}'**
  String parent_report_label_today(String date);

  /// No description provided for @parent_report_label_yesterday.
  ///
  /// In zh, this message translates to:
  /// **'昨天 · {date}'**
  String parent_report_label_yesterday(String date);

  /// No description provided for @parent_report_label_range.
  ///
  /// In zh, this message translates to:
  /// **'{start} ～ {end}'**
  String parent_report_label_range(String start, String end);

  /// No description provided for @parent_report_label_month.
  ///
  /// In zh, this message translates to:
  /// **'{year} 年 {month} 月'**
  String parent_report_label_month(int year, int month);

  /// No description provided for @parent_report_label_year.
  ///
  /// In zh, this message translates to:
  /// **'{year} 年'**
  String parent_report_label_year(int year);

  /// No description provided for @parent_report_wd_mon.
  ///
  /// In zh, this message translates to:
  /// **'一'**
  String get parent_report_wd_mon;

  /// No description provided for @parent_report_wd_tue.
  ///
  /// In zh, this message translates to:
  /// **'二'**
  String get parent_report_wd_tue;

  /// No description provided for @parent_report_wd_wed.
  ///
  /// In zh, this message translates to:
  /// **'三'**
  String get parent_report_wd_wed;

  /// No description provided for @parent_report_wd_thu.
  ///
  /// In zh, this message translates to:
  /// **'四'**
  String get parent_report_wd_thu;

  /// No description provided for @parent_report_wd_fri.
  ///
  /// In zh, this message translates to:
  /// **'五'**
  String get parent_report_wd_fri;

  /// No description provided for @parent_report_wd_sat.
  ///
  /// In zh, this message translates to:
  /// **'六'**
  String get parent_report_wd_sat;

  /// No description provided for @parent_report_wd_sun.
  ///
  /// In zh, this message translates to:
  /// **'日'**
  String get parent_report_wd_sun;

  /// No description provided for @parent_report_heat_empty.
  ///
  /// In zh, this message translates to:
  /// **'近 1 年还没有专注记录。'**
  String get parent_report_heat_empty;

  /// No description provided for @parent_report_heat_tip.
  ///
  /// In zh, this message translates to:
  /// **'{date} · {minutes} 分钟'**
  String parent_report_heat_tip(String date, int minutes);

  /// No description provided for @parent_report_month_tick.
  ///
  /// In zh, this message translates to:
  /// **'{month}月'**
  String parent_report_month_tick(int month);

  /// No description provided for @parent_report_legend_less.
  ///
  /// In zh, this message translates to:
  /// **'少'**
  String get parent_report_legend_less;

  /// No description provided for @parent_report_legend_more.
  ///
  /// In zh, this message translates to:
  /// **'多'**
  String get parent_report_legend_more;

  /// No description provided for @parent_report_streak_current.
  ///
  /// In zh, this message translates to:
  /// **'当前连续 {days} 天'**
  String parent_report_streak_current(int days);

  /// No description provided for @parent_report_streak_longest.
  ///
  /// In zh, this message translates to:
  /// **'最长连续 {days} 天'**
  String parent_report_streak_longest(int days);

  /// No description provided for @parent_report_stability_empty.
  ///
  /// In zh, this message translates to:
  /// **'近 4 周还没有专注记录。'**
  String get parent_report_stability_empty;

  /// No description provided for @parent_report_weeks_ago.
  ///
  /// In zh, this message translates to:
  /// **'{count} 周前'**
  String parent_report_weeks_ago(int count);

  /// No description provided for @parent_report_week_this.
  ///
  /// In zh, this message translates to:
  /// **'本周'**
  String get parent_report_week_this;

  /// No description provided for @parent_report_stability_score.
  ///
  /// In zh, this message translates to:
  /// **'稳定性 {percent}%'**
  String parent_report_stability_score(int percent);

  /// No description provided for @parent_report_upsell_title.
  ///
  /// In zh, this message translates to:
  /// **'解锁深度专注报告'**
  String get parent_report_upsell_title;

  /// No description provided for @parent_report_upsell_subtitle.
  ///
  /// In zh, this message translates to:
  /// **'近 4 周稳定性 · 全年热力图'**
  String get parent_report_upsell_subtitle;

  /// No description provided for @parent_report_eyecare_completed.
  ///
  /// In zh, this message translates to:
  /// **'完成护眼'**
  String get parent_report_eyecare_completed;

  /// No description provided for @parent_report_eyecare_skipped.
  ///
  /// In zh, this message translates to:
  /// **'跳过护眼'**
  String get parent_report_eyecare_skipped;

  /// No description provided for @parent_report_eyecare_duration.
  ///
  /// In zh, this message translates to:
  /// **'累计护眼时长'**
  String get parent_report_eyecare_duration;

  /// No description provided for @parent_report_eyecare_rate.
  ///
  /// In zh, this message translates to:
  /// **'跳过率'**
  String get parent_report_eyecare_rate;

  /// No description provided for @parent_report_times.
  ///
  /// In zh, this message translates to:
  /// **'{count} 次'**
  String parent_report_times(int count);

  /// No description provided for @parent_report_secs.
  ///
  /// In zh, this message translates to:
  /// **'{count} 秒'**
  String parent_report_secs(int count);

  /// No description provided for @parent_report_minutes_1f.
  ///
  /// In zh, this message translates to:
  /// **'{value} 分钟'**
  String parent_report_minutes_1f(String value);

  /// No description provided for @parent_report_eyecare_skip_note.
  ///
  /// In zh, this message translates to:
  /// **'有 {count} 次护眼被跳过（跳过的观看时长已如实计入）。'**
  String parent_report_eyecare_skip_note(int count);

  /// No description provided for @premium_table_free_pill.
  ///
  /// In zh, this message translates to:
  /// **'免费版'**
  String get premium_table_free_pill;

  /// No description provided for @premium_table_gold_pill.
  ///
  /// In zh, this message translates to:
  /// **'解锁全部功能 ★'**
  String get premium_table_gold_pill;

  /// No description provided for @premium_table_owned.
  ///
  /// In zh, this message translates to:
  /// **'已拥有'**
  String get premium_table_owned;

  /// No description provided for @premium_table_band_free.
  ///
  /// In zh, this message translates to:
  /// **'免费就能用'**
  String get premium_table_band_free;

  /// No description provided for @premium_table_row_core.
  ///
  /// In zh, this message translates to:
  /// **'核心体验全免费'**
  String get premium_table_row_core;

  /// No description provided for @premium_table_footnote_core.
  ///
  /// In zh, this message translates to:
  /// **'专注番茄钟 · 防沉迷作息 · 护眼休息 · 花园养成 · 阳光账本 · 商店兑换 · 40 级专注称号'**
  String get premium_table_footnote_core;

  /// No description provided for @premium_table_band_capacity.
  ///
  /// In zh, this message translates to:
  /// **'买断解锁 · 更大容量'**
  String get premium_table_band_capacity;

  /// No description provided for @premium_table_band_advanced.
  ///
  /// In zh, this message translates to:
  /// **'买断解锁 · 进阶能力'**
  String get premium_table_band_advanced;

  /// No description provided for @premium_table_row_report.
  ///
  /// In zh, this message translates to:
  /// **'家长专注报告'**
  String get premium_table_row_report;

  /// No description provided for @premium_table_report_days.
  ///
  /// In zh, this message translates to:
  /// **'近 7 天'**
  String get premium_table_report_days;

  /// No description provided for @premium_table_report_premium.
  ///
  /// In zh, this message translates to:
  /// **'加月 / 年报告 · 热力图'**
  String get premium_table_report_premium;

  /// No description provided for @premium_table_row_guard.
  ///
  /// In zh, this message translates to:
  /// **'守卫战卡券掉落'**
  String get premium_table_row_guard;

  /// No description provided for @premium_table_guard_free.
  ///
  /// In zh, this message translates to:
  /// **'券概率 {p}%'**
  String premium_table_guard_free(int p);

  /// No description provided for @premium_table_guard_premium.
  ///
  /// In zh, this message translates to:
  /// **'必掉券 · {c}% 掉高级宝箱（阳光翻倍 · 含免费券 · 双券 {d}%）'**
  String premium_table_guard_premium(int c, int d);

  /// No description provided for @premium_table_row_energy.
  ///
  /// In zh, this message translates to:
  /// **'守卫能量点'**
  String get premium_table_row_energy;

  /// No description provided for @premium_table_energy_free.
  ///
  /// In zh, this message translates to:
  /// **'每天 {p} 颗'**
  String premium_table_energy_free(int p);

  /// No description provided for @premium_table_energy_premium.
  ///
  /// In zh, this message translates to:
  /// **'每天 {p} 颗（双倍）'**
  String premium_table_energy_premium(int p);

  /// No description provided for @premium_table_row_one_click.
  ///
  /// In zh, this message translates to:
  /// **'花园「一键操作」'**
  String get premium_table_row_one_click;

  /// No description provided for @premium_table_row_pots.
  ///
  /// In zh, this message translates to:
  /// **'花盆上限'**
  String get premium_table_row_pots;

  /// No description provided for @premium_table_row_templates.
  ///
  /// In zh, this message translates to:
  /// **'成长项 / 奖励模板'**
  String get premium_table_row_templates;

  /// No description provided for @premium_table_row_profiles.
  ///
  /// In zh, this message translates to:
  /// **'孩子档案'**
  String get premium_table_row_profiles;

  /// No description provided for @premium_table_row_tasks.
  ///
  /// In zh, this message translates to:
  /// **'成长项模板'**
  String get premium_table_row_tasks;

  /// No description provided for @premium_table_row_rewards.
  ///
  /// In zh, this message translates to:
  /// **'奖励模板'**
  String get premium_table_row_rewards;

  /// No description provided for @premium_table_row_perks.
  ///
  /// In zh, this message translates to:
  /// **'称号属性'**
  String get premium_table_row_perks;

  /// No description provided for @premium_table_free_pots.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个'**
  String premium_table_free_pots(int count);

  /// No description provided for @premium_table_free_items.
  ///
  /// In zh, this message translates to:
  /// **'各 {count} 条'**
  String premium_table_free_items(int count);

  /// No description provided for @premium_table_free_items_single.
  ///
  /// In zh, this message translates to:
  /// **'{count} 条'**
  String premium_table_free_items_single(int count);

  /// No description provided for @premium_table_unlimited.
  ///
  /// In zh, this message translates to:
  /// **'✓ 不限'**
  String get premium_table_unlimited;

  /// No description provided for @premium_table_max.
  ///
  /// In zh, this message translates to:
  /// **'最多 {count}'**
  String premium_table_max(int count);

  /// No description provided for @premium_table_pots_note.
  ///
  /// In zh, this message translates to:
  /// **'扩容仍需花阳光'**
  String get premium_table_pots_note;

  /// No description provided for @premium_table_perks_count.
  ///
  /// In zh, this message translates to:
  /// **'✓ {count} 条'**
  String premium_table_perks_count(int count);

  /// No description provided for @premium_quota_inline_reason.
  ///
  /// In zh, this message translates to:
  /// **'免费上限 {limit}（当前 {count}）'**
  String premium_quota_inline_reason(String limit, int count);

  /// No description provided for @parent_premium_title.
  ///
  /// In zh, this message translates to:
  /// **'解锁全部功能'**
  String get parent_premium_title;

  /// No description provided for @parent_premium_hero_subtitle.
  ///
  /// In zh, this message translates to:
  /// **'一次买断，孩子的专注花园终身盛开'**
  String get parent_premium_hero_subtitle;

  /// No description provided for @parent_premium_pill_unlocked.
  ///
  /// In zh, this message translates to:
  /// **'已解锁'**
  String get parent_premium_pill_unlocked;

  /// No description provided for @parent_premium_pill_locked.
  ///
  /// In zh, this message translates to:
  /// **'未解锁'**
  String get parent_premium_pill_locked;

  /// No description provided for @parent_premium_gold_pill.
  ///
  /// In zh, this message translates to:
  /// **'一次买断 · 永久'**
  String get parent_premium_gold_pill;

  /// No description provided for @parent_premium_scene_garden_title.
  ///
  /// In zh, this message translates to:
  /// **'花园更宽敞'**
  String get parent_premium_scene_garden_title;

  /// No description provided for @parent_premium_scene_garden_detail.
  ///
  /// In zh, this message translates to:
  /// **'花盆最多 {potMax} 盆 · 一键养护'**
  String parent_premium_scene_garden_detail(int potMax);

  /// No description provided for @parent_premium_scene_routine_title.
  ///
  /// In zh, this message translates to:
  /// **'习惯随心配'**
  String get parent_premium_scene_routine_title;

  /// No description provided for @parent_premium_scene_routine_detail.
  ///
  /// In zh, this message translates to:
  /// **'成长项 / 奖励模板不限量'**
  String get parent_premium_scene_routine_detail;

  /// No description provided for @parent_premium_scene_perk_title.
  ///
  /// In zh, this message translates to:
  /// **'专属成长加成'**
  String get parent_premium_scene_perk_title;

  /// No description provided for @parent_premium_scene_perk_detail.
  ///
  /// In zh, this message translates to:
  /// **'{perkCount} 条称号属性 · 最多 {profileMax} 个孩子档案'**
  String parent_premium_scene_perk_detail(int perkCount, int profileMax);

  /// No description provided for @parent_premium_unavailable_title.
  ///
  /// In zh, this message translates to:
  /// **'暂时连不上商店'**
  String get parent_premium_unavailable_title;

  /// No description provided for @parent_premium_unavailable_body.
  ///
  /// In zh, this message translates to:
  /// **'现在无法获取商品信息，不影响你继续使用 App 的其他功能。请检查网络后再试。'**
  String get parent_premium_unavailable_body;

  /// No description provided for @parent_premium_btn_unlocked_done.
  ///
  /// In zh, this message translates to:
  /// **'已解锁 · 感谢支持'**
  String get parent_premium_btn_unlocked_done;

  /// No description provided for @parent_premium_btn_buying.
  ///
  /// In zh, this message translates to:
  /// **'购买中…'**
  String get parent_premium_btn_buying;

  /// No description provided for @parent_premium_btn_unavailable.
  ///
  /// In zh, this message translates to:
  /// **'暂不可购买'**
  String get parent_premium_btn_unavailable;

  /// No description provided for @parent_premium_btn_unlock_now.
  ///
  /// In zh, this message translates to:
  /// **'立即解锁 · {price}'**
  String parent_premium_btn_unlock_now(String price);

  /// No description provided for @parent_premium_restoring.
  ///
  /// In zh, this message translates to:
  /// **'恢复中…'**
  String get parent_premium_restoring;

  /// No description provided for @parent_premium_restore.
  ///
  /// In zh, this message translates to:
  /// **'恢复购买'**
  String get parent_premium_restore;

  /// No description provided for @parent_premium_notes_title.
  ///
  /// In zh, this message translates to:
  /// **'购买前请知悉'**
  String get parent_premium_notes_title;

  /// No description provided for @parent_premium_note_1.
  ///
  /// In zh, this message translates to:
  /// **'一次买断、永久解锁 —— 不是订阅，不会自动续费。'**
  String get parent_premium_note_1;

  /// No description provided for @parent_premium_note_2.
  ///
  /// In zh, this message translates to:
  /// **'同一 Apple ID 换手机 / 卸载重装后，点「恢复购买」即可找回。'**
  String get parent_premium_note_2;

  /// No description provided for @parent_premium_note_3.
  ///
  /// In zh, this message translates to:
  /// **'⚠️ 在 iOS 上购买的内容，无法在 Android 设备上「恢复购买」（反之亦然）。'**
  String get parent_premium_note_3;

  /// No description provided for @parent_premium_note_4.
  ///
  /// In zh, this message translates to:
  /// **'支付通过 Apple App Store 完成，开发者不会接触到你的任何支付信息。'**
  String get parent_premium_note_4;

  /// No description provided for @parent_premium_snack_unlocked.
  ///
  /// In zh, this message translates to:
  /// **'已解锁，感谢支持 🌻'**
  String get parent_premium_snack_unlocked;

  /// No description provided for @parent_premium_snack_incomplete.
  ///
  /// In zh, this message translates to:
  /// **'购买未完成，可稍后再试'**
  String get parent_premium_snack_incomplete;

  /// No description provided for @parent_premium_snack_buy_failed.
  ///
  /// In zh, this message translates to:
  /// **'购买失败，请稍后重试'**
  String get parent_premium_snack_buy_failed;

  /// No description provided for @parent_premium_snack_restored.
  ///
  /// In zh, this message translates to:
  /// **'已恢复购买，欢迎回来 🌻'**
  String get parent_premium_snack_restored;

  /// No description provided for @parent_premium_snack_nothing.
  ///
  /// In zh, this message translates to:
  /// **'没有找到可恢复的购买记录'**
  String get parent_premium_snack_nothing;

  /// No description provided for @parent_premium_snack_restore_net.
  ///
  /// In zh, this message translates to:
  /// **'恢复失败，请检查网络后重试'**
  String get parent_premium_snack_restore_net;

  /// No description provided for @parent_premium_snack_restore_failed.
  ///
  /// In zh, this message translates to:
  /// **'恢复失败，请稍后重试'**
  String get parent_premium_snack_restore_failed;

  /// No description provided for @parent_premium_code_btn_unlock.
  ///
  /// In zh, this message translates to:
  /// **'输入激活码解锁'**
  String get parent_premium_code_btn_unlock;

  /// No description provided for @parent_premium_code_activating.
  ///
  /// In zh, this message translates to:
  /// **'激活中…'**
  String get parent_premium_code_activating;

  /// No description provided for @parent_premium_code_dialog_title.
  ///
  /// In zh, this message translates to:
  /// **'输入激活码'**
  String get parent_premium_code_dialog_title;

  /// No description provided for @parent_premium_code_dialog_hint.
  ///
  /// In zh, this message translates to:
  /// **'请粘贴在官网购买后收到的激活码，大小写与字符都要完整。'**
  String get parent_premium_code_dialog_hint;

  /// No description provided for @parent_premium_code_dialog_field.
  ///
  /// In zh, this message translates to:
  /// **'激活码'**
  String get parent_premium_code_dialog_field;

  /// No description provided for @parent_premium_code_dialog_paste.
  ///
  /// In zh, this message translates to:
  /// **'从剪贴板粘贴'**
  String get parent_premium_code_dialog_paste;

  /// No description provided for @parent_premium_code_dialog_cancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get parent_premium_code_dialog_cancel;

  /// No description provided for @parent_premium_code_dialog_confirm.
  ///
  /// In zh, this message translates to:
  /// **'解锁'**
  String get parent_premium_code_dialog_confirm;

  /// No description provided for @parent_premium_code_snack_already.
  ///
  /// In zh, this message translates to:
  /// **'你已经解锁过了，无需再次输入 🌻'**
  String get parent_premium_code_snack_already;

  /// No description provided for @parent_premium_code_snack_malformed.
  ///
  /// In zh, this message translates to:
  /// **'激活码格式不对，请完整复制'**
  String get parent_premium_code_snack_malformed;

  /// No description provided for @parent_premium_code_snack_invalid.
  ///
  /// In zh, this message translates to:
  /// **'激活码无效，请核对后再试'**
  String get parent_premium_code_snack_invalid;

  /// No description provided for @parent_premium_code_snack_retry.
  ///
  /// In zh, this message translates to:
  /// **'激活失败，请稍后重试或联系我们'**
  String get parent_premium_code_snack_retry;

  /// No description provided for @parent_premium_code_snack_paste_empty.
  ///
  /// In zh, this message translates to:
  /// **'剪贴板里没有文字'**
  String get parent_premium_code_snack_paste_empty;

  /// No description provided for @parent_premium_note_android.
  ///
  /// In zh, this message translates to:
  /// **'安卓版由官网直供：付款后你会收到一枚激活码，点「输入激活码解锁」即可解锁。'**
  String get parent_premium_note_android;

  /// No description provided for @parent_premium_redeem_serial_label.
  ///
  /// In zh, this message translates to:
  /// **'激活码 #{serial}'**
  String parent_premium_redeem_serial_label(int serial);

  /// No description provided for @parent_premium_alipay_btn_buy.
  ///
  /// In zh, this message translates to:
  /// **'支付宝购买 ¥49.90'**
  String get parent_premium_alipay_btn_buy;

  /// No description provided for @parent_premium_alipay_btn_continue.
  ///
  /// In zh, this message translates to:
  /// **'继续支付'**
  String get parent_premium_alipay_btn_continue;

  /// No description provided for @parent_premium_alipay_btn_reorder.
  ///
  /// In zh, this message translates to:
  /// **'重新下单'**
  String get parent_premium_alipay_btn_reorder;

  /// No description provided for @parent_premium_alipay_code_entry.
  ///
  /// In zh, this message translates to:
  /// **'输入激活码'**
  String get parent_premium_alipay_code_entry;

  /// No description provided for @parent_premium_alipay_reclaim.
  ///
  /// In zh, this message translates to:
  /// **'已付款但未解锁？重新领取'**
  String get parent_premium_alipay_reclaim;

  /// No description provided for @parent_premium_alipay_phase_awaiting.
  ///
  /// In zh, this message translates to:
  /// **'订单已创建，请在支付宝完成付款'**
  String get parent_premium_alipay_phase_awaiting;

  /// No description provided for @parent_premium_alipay_phase_paid.
  ///
  /// In zh, this message translates to:
  /// **'支付已提交，正在确认结果，请勿关闭页面'**
  String get parent_premium_alipay_phase_paid;

  /// No description provided for @parent_premium_alipay_phase_issuing.
  ///
  /// In zh, this message translates to:
  /// **'正在为你开通，请稍候'**
  String get parent_premium_alipay_phase_issuing;

  /// No description provided for @parent_premium_alipay_phase_unlocked.
  ///
  /// In zh, this message translates to:
  /// **'已解锁，感谢支持！'**
  String get parent_premium_alipay_phase_unlocked;

  /// No description provided for @parent_premium_alipay_phase_expired.
  ///
  /// In zh, this message translates to:
  /// **'订单已超时，请重新下单'**
  String get parent_premium_alipay_phase_expired;

  /// No description provided for @parent_premium_alipay_phase_duplicate.
  ///
  /// In zh, this message translates to:
  /// **'你已经解锁过了，无需重复操作'**
  String get parent_premium_alipay_phase_duplicate;

  /// No description provided for @parent_premium_alipay_err_pool.
  ///
  /// In zh, this message translates to:
  /// **'暂时无法购买，请联系客服'**
  String get parent_premium_alipay_err_pool;

  /// No description provided for @parent_premium_alipay_err_token.
  ///
  /// In zh, this message translates to:
  /// **'领取凭据不匹配，请联系客服'**
  String get parent_premium_alipay_err_token;

  /// No description provided for @parent_premium_alipay_err_retry.
  ///
  /// In zh, this message translates to:
  /// **'稍后重试或联系我们'**
  String get parent_premium_alipay_err_retry;

  /// No description provided for @parent_premium_alipay_note_refund.
  ///
  /// In zh, this message translates to:
  /// **'虚拟商品激活后不支持退款'**
  String get parent_premium_alipay_note_refund;

  /// No description provided for @parent_reward_category_label.
  ///
  /// In zh, this message translates to:
  /// **'分类'**
  String get parent_reward_category_label;

  /// No description provided for @shared_lang_zh_name.
  ///
  /// In zh, this message translates to:
  /// **'简体中文'**
  String get shared_lang_zh_name;

  /// No description provided for @shared_task_category_other.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get shared_task_category_other;

  /// No description provided for @shared_task_category_learning.
  ///
  /// In zh, this message translates to:
  /// **'学习'**
  String get shared_task_category_learning;

  /// No description provided for @shared_task_category_sports.
  ///
  /// In zh, this message translates to:
  /// **'运动'**
  String get shared_task_category_sports;

  /// No description provided for @shared_task_category_life.
  ///
  /// In zh, this message translates to:
  /// **'生活'**
  String get shared_task_category_life;

  /// No description provided for @shared_task_category_habit.
  ///
  /// In zh, this message translates to:
  /// **'习惯'**
  String get shared_task_category_habit;

  /// No description provided for @shared_task_category_wish.
  ///
  /// In zh, this message translates to:
  /// **'许愿'**
  String get shared_task_category_wish;

  /// No description provided for @shared_reward_content_other.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get shared_reward_content_other;

  /// No description provided for @shared_reward_content_snacks.
  ///
  /// In zh, this message translates to:
  /// **'零食'**
  String get shared_reward_content_snacks;

  /// No description provided for @shared_reward_content_play.
  ///
  /// In zh, this message translates to:
  /// **'游玩'**
  String get shared_reward_content_play;

  /// No description provided for @shared_reward_content_entertainment.
  ///
  /// In zh, this message translates to:
  /// **'娱乐'**
  String get shared_reward_content_entertainment;

  /// No description provided for @shared_reward_content_toys.
  ///
  /// In zh, this message translates to:
  /// **'玩具'**
  String get shared_reward_content_toys;

  /// No description provided for @shared_reward_content_books.
  ///
  /// In zh, this message translates to:
  /// **'阅读'**
  String get shared_reward_content_books;

  /// No description provided for @shared_species_sunflower.
  ///
  /// In zh, this message translates to:
  /// **'向日葵'**
  String get shared_species_sunflower;

  /// No description provided for @shared_species_moon_orchid.
  ///
  /// In zh, this message translates to:
  /// **'月光兰'**
  String get shared_species_moon_orchid;

  /// No description provided for @shared_species_tomato.
  ///
  /// In zh, this message translates to:
  /// **'番茄'**
  String get shared_species_tomato;

  /// No description provided for @shared_species_strawberry.
  ///
  /// In zh, this message translates to:
  /// **'草莓'**
  String get shared_species_strawberry;

  /// No description provided for @shared_species_coral_orchid.
  ///
  /// In zh, this message translates to:
  /// **'珊瑚岭兰'**
  String get shared_species_coral_orchid;

  /// No description provided for @shared_species_jade_hydrangea.
  ///
  /// In zh, this message translates to:
  /// **'翡翠绣球'**
  String get shared_species_jade_hydrangea;

  /// No description provided for @shared_species_grape.
  ///
  /// In zh, this message translates to:
  /// **'葡萄'**
  String get shared_species_grape;

  /// No description provided for @shared_species_rose.
  ///
  /// In zh, this message translates to:
  /// **'玫瑰'**
  String get shared_species_rose;

  /// No description provided for @shared_species_lotus.
  ///
  /// In zh, this message translates to:
  /// **'荷花'**
  String get shared_species_lotus;

  /// No description provided for @shared_species_blueberry.
  ///
  /// In zh, this message translates to:
  /// **'蓝莓'**
  String get shared_species_blueberry;

  /// No description provided for @shared_species_rafflesia.
  ///
  /// In zh, this message translates to:
  /// **'大王花'**
  String get shared_species_rafflesia;

  /// No description provided for @shared_species_flame_flower.
  ///
  /// In zh, this message translates to:
  /// **'火焰花'**
  String get shared_species_flame_flower;

  /// No description provided for @shared_species_golden_lotus.
  ///
  /// In zh, this message translates to:
  /// **'地涌金莲'**
  String get shared_species_golden_lotus;

  /// No description provided for @shared_species_cactus.
  ///
  /// In zh, this message translates to:
  /// **'仙人掌'**
  String get shared_species_cactus;

  /// No description provided for @shared_species_anemone_grass.
  ///
  /// In zh, this message translates to:
  /// **'海葵草'**
  String get shared_species_anemone_grass;

  /// No description provided for @shared_weekday_mon.
  ///
  /// In zh, this message translates to:
  /// **'周一'**
  String get shared_weekday_mon;

  /// No description provided for @shared_weekday_tue.
  ///
  /// In zh, this message translates to:
  /// **'周二'**
  String get shared_weekday_tue;

  /// No description provided for @shared_weekday_wed.
  ///
  /// In zh, this message translates to:
  /// **'周三'**
  String get shared_weekday_wed;

  /// No description provided for @shared_weekday_thu.
  ///
  /// In zh, this message translates to:
  /// **'周四'**
  String get shared_weekday_thu;

  /// No description provided for @shared_weekday_fri.
  ///
  /// In zh, this message translates to:
  /// **'周五'**
  String get shared_weekday_fri;

  /// No description provided for @shared_weekday_sat.
  ///
  /// In zh, this message translates to:
  /// **'周六'**
  String get shared_weekday_sat;

  /// No description provided for @shared_weekday_sun.
  ///
  /// In zh, this message translates to:
  /// **'周日'**
  String get shared_weekday_sun;

  /// No description provided for @parent_report_bucket_week.
  ///
  /// In zh, this message translates to:
  /// **'第{index}周'**
  String parent_report_bucket_week(int index);

  /// No description provided for @shared_perk_water_discount.
  ///
  /// In zh, this message translates to:
  /// **'浇水消耗 −{value}'**
  String shared_perk_water_discount(int value);

  /// No description provided for @shared_perk_fertilize_discount.
  ///
  /// In zh, this message translates to:
  /// **'施肥消耗 −{value}'**
  String shared_perk_fertilize_discount(int value);

  /// No description provided for @shared_perk_weed_bonus.
  ///
  /// In zh, this message translates to:
  /// **'除草奖励 +{value}'**
  String shared_perk_weed_bonus(int value);

  /// No description provided for @shared_perk_pest_bonus.
  ///
  /// In zh, this message translates to:
  /// **'除虫奖励 +{value}'**
  String shared_perk_pest_bonus(int value);

  /// No description provided for @shared_perk_bloom_bonus.
  ///
  /// In zh, this message translates to:
  /// **'开花阳光 +{value}'**
  String shared_perk_bloom_bonus(int value);

  /// No description provided for @shared_perk_dew_bonus.
  ///
  /// In zh, this message translates to:
  /// **'晨露阳光 +{value}'**
  String shared_perk_dew_bonus(int value);

  /// No description provided for @shared_perk_eyecare_bonus.
  ///
  /// In zh, this message translates to:
  /// **'护眼奖励 +{value}'**
  String shared_perk_eyecare_bonus(int value);

  /// No description provided for @shared_perk_expand_discount.
  ///
  /// In zh, this message translates to:
  /// **'花盆扩容 −{value}'**
  String shared_perk_expand_discount(int value);

  /// No description provided for @shared_perk_shovel_refund.
  ///
  /// In zh, this message translates to:
  /// **'铲除退款 +{value}'**
  String shared_perk_shovel_refund(int value);

  /// No description provided for @shared_duration_minutes.
  ///
  /// In zh, this message translates to:
  /// **'{m} 分钟'**
  String shared_duration_minutes(int m);

  /// No description provided for @shared_duration_hours.
  ///
  /// In zh, this message translates to:
  /// **'{h} 小时'**
  String shared_duration_hours(int h);

  /// No description provided for @shared_duration_hours_minutes.
  ///
  /// In zh, this message translates to:
  /// **'{h} 小时 {m} 分钟'**
  String shared_duration_hours_minutes(int h, int m);

  /// No description provided for @shared_level_gap_next.
  ///
  /// In zh, this message translates to:
  /// **'距 Lv.{n} 还差 {duration}'**
  String shared_level_gap_next(int n, String duration);

  /// No description provided for @shared_level_gap_max.
  ///
  /// In zh, this message translates to:
  /// **'已是最高称号 · {title}'**
  String shared_level_gap_max(String title);

  /// No description provided for @shared_reward_weekly_limit.
  ///
  /// In zh, this message translates to:
  /// **'周限 {remaining} 次'**
  String shared_reward_weekly_limit(int remaining);

  /// No description provided for @shared_reward_unlimited.
  ///
  /// In zh, this message translates to:
  /// **'不限次数'**
  String get shared_reward_unlimited;

  /// No description provided for @shared_plant_err_species_not_found.
  ///
  /// In zh, this message translates to:
  /// **'未找到该植物物种'**
  String get shared_plant_err_species_not_found;

  /// No description provided for @shared_plant_err_pot_out_of_capacity.
  ///
  /// In zh, this message translates to:
  /// **'花盆序号超出容量（{pot} / {capacity}）'**
  String shared_plant_err_pot_out_of_capacity(int pot, int capacity);

  /// No description provided for @shared_plant_err_pot_occupied.
  ///
  /// In zh, this message translates to:
  /// **'花盆 #{pot} 已被占用，请先清理'**
  String shared_plant_err_pot_occupied(int pot);

  /// No description provided for @shared_plant_err_premium_fragments_only.
  ///
  /// In zh, this message translates to:
  /// **'精英植物只能用碎片兑换'**
  String get shared_plant_err_premium_fragments_only;

  /// No description provided for @shared_plant_err_seed_empty.
  ///
  /// In zh, this message translates to:
  /// **'种子已用完，去开花收集新的种子吧'**
  String get shared_plant_err_seed_empty;

  /// No description provided for @shared_plant_err_sunlight_not_enough.
  ///
  /// In zh, this message translates to:
  /// **'阳光不足，还差 {short} 阳光'**
  String shared_plant_err_sunlight_not_enough(int short);

  /// No description provided for @shared_plant_err_fragments_not_enough.
  ///
  /// In zh, this message translates to:
  /// **'碎片不足，还差 {short} 片'**
  String shared_plant_err_fragments_not_enough(int short);

  /// No description provided for @shared_plant_err_care_state_invalid.
  ///
  /// In zh, this message translates to:
  /// **'仅成长中/开花/枯萎植物可养护'**
  String get shared_plant_err_care_state_invalid;

  /// No description provided for @shared_plant_err_water_daily_limit.
  ///
  /// In zh, this message translates to:
  /// **'今日浇水已达 {max} 次上限'**
  String shared_plant_err_water_daily_limit(int max);

  /// No description provided for @shared_plant_err_water_interval.
  ///
  /// In zh, this message translates to:
  /// **'浇水间隔需 {interval} 分钟，还需 {wait} 分钟'**
  String shared_plant_err_water_interval(int interval, int wait);

  /// No description provided for @shared_plant_err_fertilize_daily_limit.
  ///
  /// In zh, this message translates to:
  /// **'今日施肥已达 {max} 次上限'**
  String shared_plant_err_fertilize_daily_limit(int max);

  /// No description provided for @shared_plant_err_plant_not_found.
  ///
  /// In zh, this message translates to:
  /// **'植物不存在'**
  String get shared_plant_err_plant_not_found;

  /// No description provided for @shared_plant_err_already_wilted.
  ///
  /// In zh, this message translates to:
  /// **'这株已经枯萎了，不用清理啦'**
  String get shared_plant_err_already_wilted;

  /// No description provided for @shared_plant_err_no_weed.
  ///
  /// In zh, this message translates to:
  /// **'这盆没有杂草哦'**
  String get shared_plant_err_no_weed;

  /// No description provided for @shared_plant_err_no_pest.
  ///
  /// In zh, this message translates to:
  /// **'这盆没有害虫哦'**
  String get shared_plant_err_no_pest;

  /// No description provided for @shared_plant_err_garden_full.
  ///
  /// In zh, this message translates to:
  /// **'花园已达当前档位容量上限（{limit} 盆），解锁可扩容'**
  String shared_plant_err_garden_full(int limit);

  /// No description provided for @shared_plant_err_reward_not_mature.
  ///
  /// In zh, this message translates to:
  /// **'奖励还没成熟，或已经被领取啦'**
  String get shared_plant_err_reward_not_mature;

  /// No description provided for @shared_checkin_err_linked_auto.
  ///
  /// In zh, this message translates to:
  /// **'这个成长项要在专注里自动完成哦'**
  String get shared_checkin_err_linked_auto;

  /// No description provided for @shared_checkin_err_already_done.
  ///
  /// In zh, this message translates to:
  /// **'这个成长项今天已经做到啦'**
  String get shared_checkin_err_already_done;

  /// No description provided for @shared_checkin_err_not_linked.
  ///
  /// In zh, this message translates to:
  /// **'非联动成长项不能走专注结算'**
  String get shared_checkin_err_not_linked;

  /// No description provided for @shared_checkin_err_session_not_today.
  ///
  /// In zh, this message translates to:
  /// **'这次专注不在今天，不能结算今天的成长项'**
  String get shared_checkin_err_session_not_today;

  /// No description provided for @shared_checkin_err_session_used.
  ///
  /// In zh, this message translates to:
  /// **'这次专注已经结算过成长项啦'**
  String get shared_checkin_err_session_used;

  /// No description provided for @shared_checkin_err_not_found.
  ///
  /// In zh, this message translates to:
  /// **'找不到这条记录，可能已被删除'**
  String get shared_checkin_err_not_found;

  /// No description provided for @shared_checkin_err_already_verified.
  ///
  /// In zh, this message translates to:
  /// **'这条记录已经处理过啦，不能重复核销'**
  String get shared_checkin_err_already_verified;

  /// No description provided for @shared_checkin_err_already_rejected.
  ///
  /// In zh, this message translates to:
  /// **'这条记录已经处理过啦，不能重复处理'**
  String get shared_checkin_err_already_rejected;

  /// No description provided for @shared_checkin_err_race.
  ///
  /// In zh, this message translates to:
  /// **'这条记录刚刚已经被处理过了'**
  String get shared_checkin_err_race;

  /// No description provided for @seed_task_homework.
  ///
  /// In zh, this message translates to:
  /// **'完成学校作业'**
  String get seed_task_homework;

  /// No description provided for @seed_task_math.
  ///
  /// In zh, this message translates to:
  /// **'练习数学口算'**
  String get seed_task_math;

  /// No description provided for @seed_task_read.
  ///
  /// In zh, this message translates to:
  /// **'阅读 20 分钟'**
  String get seed_task_read;

  /// No description provided for @seed_task_rope_skip.
  ///
  /// In zh, this message translates to:
  /// **'1分钟跳绳170个以上'**
  String get seed_task_rope_skip;

  /// No description provided for @seed_task_chores.
  ///
  /// In zh, this message translates to:
  /// **'帮助家长打扫卫生'**
  String get seed_task_chores;

  /// No description provided for @seed_reward_snack.
  ///
  /// In zh, this message translates to:
  /// **'小零食'**
  String get seed_reward_snack;

  /// No description provided for @seed_reward_extra_play.
  ///
  /// In zh, this message translates to:
  /// **'睡前多玩10分钟'**
  String get seed_reward_extra_play;

  /// No description provided for @seed_reward_cartoon.
  ///
  /// In zh, this message translates to:
  /// **'看一集动画片'**
  String get seed_reward_cartoon;

  /// No description provided for @seed_reward_toy.
  ///
  /// In zh, this message translates to:
  /// **'买一个小玩具'**
  String get seed_reward_toy;

  /// No description provided for @seed_reward_weekend_outing.
  ///
  /// In zh, this message translates to:
  /// **'周末出去玩'**
  String get seed_reward_weekend_outing;

  /// No description provided for @shared_child_default_name.
  ///
  /// In zh, this message translates to:
  /// **'孩子'**
  String get shared_child_default_name;

  /// No description provided for @child_hist_ref_focus.
  ///
  /// In zh, this message translates to:
  /// **'专注产出'**
  String get child_hist_ref_focus;

  /// No description provided for @child_hist_ref_focus_session.
  ///
  /// In zh, this message translates to:
  /// **'专注'**
  String get child_hist_ref_focus_session;

  /// No description provided for @child_hist_ref_focus_task_reward.
  ///
  /// In zh, this message translates to:
  /// **'专注任务奖励'**
  String get child_hist_ref_focus_task_reward;

  /// No description provided for @child_hist_ref_task_checkin.
  ///
  /// In zh, this message translates to:
  /// **'成长项奖励'**
  String get child_hist_ref_task_checkin;

  /// No description provided for @child_hist_ref_plant_plant.
  ///
  /// In zh, this message translates to:
  /// **'种植植物'**
  String get child_hist_ref_plant_plant;

  /// No description provided for @child_hist_ref_plant_water.
  ///
  /// In zh, this message translates to:
  /// **'浇水'**
  String get child_hist_ref_plant_water;

  /// No description provided for @child_hist_ref_plant_fertilize.
  ///
  /// In zh, this message translates to:
  /// **'施肥'**
  String get child_hist_ref_plant_fertilize;

  /// No description provided for @child_hist_ref_plant_revive.
  ///
  /// In zh, this message translates to:
  /// **'救回植物'**
  String get child_hist_ref_plant_revive;

  /// No description provided for @child_hist_ref_plant_expand.
  ///
  /// In zh, this message translates to:
  /// **'花园扩容'**
  String get child_hist_ref_plant_expand;

  /// No description provided for @child_hist_ref_plant_weed.
  ///
  /// In zh, this message translates to:
  /// **'拔草'**
  String get child_hist_ref_plant_weed;

  /// No description provided for @child_hist_ref_plant_pest.
  ///
  /// In zh, this message translates to:
  /// **'除虫'**
  String get child_hist_ref_plant_pest;

  /// No description provided for @child_hist_ref_plant_death_refund.
  ///
  /// In zh, this message translates to:
  /// **'植物死亡返还'**
  String get child_hist_ref_plant_death_refund;

  /// No description provided for @child_hist_ref_eye_care_break.
  ///
  /// In zh, this message translates to:
  /// **'护眼'**
  String get child_hist_ref_eye_care_break;

  /// No description provided for @child_hist_ref_plant_shovel_refund.
  ///
  /// In zh, this message translates to:
  /// **'铲除返还'**
  String get child_hist_ref_plant_shovel_refund;

  /// No description provided for @child_hist_ref_bloom_reward.
  ///
  /// In zh, this message translates to:
  /// **'开花奖励'**
  String get child_hist_ref_bloom_reward;

  /// No description provided for @child_hist_ref_bloom_reward_24h.
  ///
  /// In zh, this message translates to:
  /// **'花开回访奖励'**
  String get child_hist_ref_bloom_reward_24h;

  /// No description provided for @child_hist_ref_redeem.
  ///
  /// In zh, this message translates to:
  /// **'兑换奖励'**
  String get child_hist_ref_redeem;

  /// No description provided for @child_hist_ref_redemption.
  ///
  /// In zh, this message translates to:
  /// **'兑换奖励'**
  String get child_hist_ref_redemption;

  /// No description provided for @child_hist_ref_queue_release.
  ///
  /// In zh, this message translates to:
  /// **'阳光池释放'**
  String get child_hist_ref_queue_release;

  /// No description provided for @child_hist_ref_parent_gift.
  ///
  /// In zh, this message translates to:
  /// **'家长赠予'**
  String get child_hist_ref_parent_gift;

  /// No description provided for @child_hist_ref_debug_grant.
  ///
  /// In zh, this message translates to:
  /// **'调试发放'**
  String get child_hist_ref_debug_grant;

  /// No description provided for @child_hist_ref_focus_level_up.
  ///
  /// In zh, this message translates to:
  /// **'专注升级'**
  String get child_hist_ref_focus_level_up;

  /// No description provided for @child_hist_ref_guard_pay.
  ///
  /// In zh, this message translates to:
  /// **'请守卫出手'**
  String get child_hist_ref_guard_pay;

  /// No description provided for @child_hist_ref_guard_win.
  ///
  /// In zh, this message translates to:
  /// **'赶跑偷菜贼'**
  String get child_hist_ref_guard_win;

  /// No description provided for @child_hist_ref_guard_stolen.
  ///
  /// In zh, this message translates to:
  /// **'被偷菜贼偷走'**
  String get child_hist_ref_guard_stolen;

  /// No description provided for @child_eyecare_seg_default.
  ///
  /// In zh, this message translates to:
  /// **'跟着动画一起做，保护眼睛'**
  String get child_eyecare_seg_default;

  /// No description provided for @shared_perk_name_eye_care.
  ///
  /// In zh, this message translates to:
  /// **'护眼'**
  String get shared_perk_name_eye_care;

  /// No description provided for @shared_perk_name_water.
  ///
  /// In zh, this message translates to:
  /// **'浇水'**
  String get shared_perk_name_water;

  /// No description provided for @shared_perk_name_fertilize.
  ///
  /// In zh, this message translates to:
  /// **'施肥'**
  String get shared_perk_name_fertilize;

  /// No description provided for @shared_perk_name_weed.
  ///
  /// In zh, this message translates to:
  /// **'除草'**
  String get shared_perk_name_weed;

  /// No description provided for @shared_perk_name_pest.
  ///
  /// In zh, this message translates to:
  /// **'除虫'**
  String get shared_perk_name_pest;

  /// No description provided for @shared_perk_name_bloom.
  ///
  /// In zh, this message translates to:
  /// **'绽放'**
  String get shared_perk_name_bloom;

  /// No description provided for @shared_perk_name_dew.
  ///
  /// In zh, this message translates to:
  /// **'晨露'**
  String get shared_perk_name_dew;

  /// No description provided for @shared_perk_name_pot_expand.
  ///
  /// In zh, this message translates to:
  /// **'扩盆'**
  String get shared_perk_name_pot_expand;

  /// No description provided for @shared_perk_name_shovel.
  ///
  /// In zh, this message translates to:
  /// **'铲除'**
  String get shared_perk_name_shovel;

  /// No description provided for @shared_default_child_name.
  ///
  /// In zh, this message translates to:
  /// **'孩子'**
  String get shared_default_child_name;

  /// 专注称号 · Lv.1 称号节点（索引与 kFocusLevelTitleLevels 一一对应）
  ///
  /// In zh, this message translates to:
  /// **'专注小萌芽'**
  String get shared_title_lv1;

  /// 专注称号 · Lv.5 称号节点（索引与 kFocusLevelTitleLevels 一一对应）
  ///
  /// In zh, this message translates to:
  /// **'专注小苗苗'**
  String get shared_title_lv5;

  /// 专注称号 · Lv.10 称号节点（索引与 kFocusLevelTitleLevels 一一对应）
  ///
  /// In zh, this message translates to:
  /// **'静心小书童'**
  String get shared_title_lv10;

  /// 专注称号 · Lv.15 称号节点（索引与 kFocusLevelTitleLevels 一一对应）
  ///
  /// In zh, this message translates to:
  /// **'时光小卫士'**
  String get shared_title_lv15;

  /// 专注称号 · Lv.20 称号节点（索引与 kFocusLevelTitleLevels 一一对应）
  ///
  /// In zh, this message translates to:
  /// **'专心小骑士'**
  String get shared_title_lv20;

  /// 专注称号 · Lv.25 称号节点（索引与 kFocusLevelTitleLevels 一一对应）
  ///
  /// In zh, this message translates to:
  /// **'守时小星使'**
  String get shared_title_lv25;

  /// 专注称号 · Lv.30 称号节点（索引与 kFocusLevelTitleLevels 一一对应）
  ///
  /// In zh, this message translates to:
  /// **'专注小法师'**
  String get shared_title_lv30;

  /// 专注称号 · Lv.35 称号节点（索引与 kFocusLevelTitleLevels 一一对应）
  ///
  /// In zh, this message translates to:
  /// **'星辰守护者'**
  String get shared_title_lv35;

  /// 专注称号 · Lv.40 称号节点（索引与 kFocusLevelTitleLevels 一一对应）
  ///
  /// In zh, this message translates to:
  /// **'时光大贤者'**
  String get shared_title_lv40;

  /// 物种图鉴 · 向日葵一句话介绍（选种卡背面，F147 自 species_lore.dart 迁入）
  ///
  /// In zh, this message translates to:
  /// **'跟着太阳转头的金脸盘'**
  String get species_lore_sunflower_intro;

  /// 物种图鉴 · 向日葵小故事（选种卡背面，F147 自 species_lore.dart 迁入）
  ///
  /// In zh, this message translates to:
  /// **'小向日葵每天仰着头看太阳，太阳去哪儿它就看哪儿，慢慢就长出了金灿灿的圆脸盘，成了花园里最亮的小太阳。'**
  String get species_lore_sunflower_story;

  /// 物种图鉴 · 番茄一句话介绍（选种卡背面，F147 自 species_lore.dart 迁入）
  ///
  /// In zh, this message translates to:
  /// **'一串串红红的小灯笼'**
  String get species_lore_tomato_intro;

  /// 物种图鉴 · 番茄小故事（选种卡背面，F147 自 species_lore.dart 迁入）
  ///
  /// In zh, this message translates to:
  /// **'番茄小时候是绿色的，晒着晒着就害羞起来，脸越来越红，熟透了就像小灯笼一样挂在枝头。'**
  String get species_lore_tomato_story;

  /// 物种图鉴 · 草莓一句话介绍（选种卡背面，F147 自 species_lore.dart 迁入）
  ///
  /// In zh, this message translates to:
  /// **'带芝麻点的心形果子'**
  String get species_lore_strawberry_intro;

  /// 物种图鉴 · 草莓小故事（选种卡背面，F147 自 species_lore.dart 迁入）
  ///
  /// In zh, this message translates to:
  /// **'草莓身上布满了小芝麻——其实每粒「芝麻」都是一颗真正的小种子，一颗草莓能藏两百粒种子呢！'**
  String get species_lore_strawberry_story;

  /// 物种图鉴 · 月光兰一句话介绍（选种卡背面，F147 自 species_lore.dart 迁入）
  ///
  /// In zh, this message translates to:
  /// **'月光下才肯开放'**
  String get species_lore_moon_orchid_intro;

  /// 物种图鉴 · 月光兰小故事（选种卡背面，F147 自 species_lore.dart 迁入）
  ///
  /// In zh, this message translates to:
  /// **'月光兰白天呼呼大睡，月亮升起才轻轻张开花瓣，把月光酿成淡淡的香气，陪小朋友甜甜入睡。'**
  String get species_lore_moon_orchid_story;

  /// 物种图鉴 · 珊瑚岭兰一句话介绍（选种卡背面，F147 自 species_lore.dart 迁入）
  ///
  /// In zh, this message translates to:
  /// **'像海底珊瑚一样粉'**
  String get species_lore_coral_orchid_intro;

  /// 物种图鉴 · 珊瑚岭兰小故事（选种卡背面，F147 自 species_lore.dart 迁入）
  ///
  /// In zh, this message translates to:
  /// **'传说它是海里的珊瑚上岸做的梦，梦里开出了粉色的花，从此叶子间总藏着小海螺的悄悄话。'**
  String get species_lore_coral_orchid_story;

  /// 物种图鉴 · 翡翠绣球一句话介绍（选种卡背面，F147 自 species_lore.dart 迁入）
  ///
  /// In zh, this message translates to:
  /// **'许多小花抱成一个大球'**
  String get species_lore_jade_hydrangea_intro;

  /// 物种图鉴 · 翡翠绣球小故事（选种卡背面，F147 自 species_lore.dart 迁入）
  ///
  /// In zh, this message translates to:
  /// **'翡翠绣球由几十朵小花手拉手抱成一团，风再大也吹不散，因为它相信：团结的花最漂亮。'**
  String get species_lore_jade_hydrangea_story;

  /// 物种图鉴 · 葡萄一句话介绍（选种卡背面，F151 新增）
  ///
  /// In zh, this message translates to:
  /// **'一串串紫珍珠'**
  String get species_lore_grape_intro;

  /// 物种图鉴 · 葡萄小故事（选种卡背面，F151 新增）
  ///
  /// In zh, this message translates to:
  /// **'葡萄是爬藤小能手，天生带着「小卷须」当抓手，一格一格往上爬。它结果不像别的花先开花后长果——葡萄的小花还没张开，果子就悄悄冒出来啦。'**
  String get species_lore_grape_story;

  /// 物种图鉴 · 玫瑰一句话介绍（选种卡背面，F153 新增）
  ///
  /// In zh, this message translates to:
  /// **'带刺的小卫士'**
  String get species_lore_rose_intro;

  /// 物种图鉴 · 玫瑰小故事（选种卡背面，F153 新增）
  ///
  /// In zh, this message translates to:
  /// **'玫瑰身上的小刺是它的「铠甲」，专门保护软软的花瓣不被小动物一口吃掉。我们闻到的玫瑰香，是花瓣里藏着的小油滴在悄悄散发——要好多好多花瓣，才能收满一小瓶玫瑰香水呢。'**
  String get species_lore_rose_story;

  /// 物种图鉴 · 荷花一句话介绍（选种卡背面，新增）
  ///
  /// In zh, this message translates to:
  /// **'泥里长出的花'**
  String get species_lore_lotus_intro;

  /// 物种图鉴 · 荷花小故事（选种卡背面，新增）
  ///
  /// In zh, this message translates to:
  /// **'荷花的根扎在黑黑的泥里，叶子却要一路伸到水面上晒太阳。荷叶表面有一层看不见的蜡，水珠落上去会变成圆圆的小球滚下来，顺手把灰尘也带走了——所以荷叶总是干干净净的。'**
  String get species_lore_lotus_story;

  /// 物种图鉴 · 蓝莓一句话介绍（选种卡背面，新增）
  ///
  /// In zh, this message translates to:
  /// **'蓝色的小圆球'**
  String get species_lore_blueberry_intro;

  /// 物种图鉴 · 蓝莓小故事（选种卡背面，新增）
  ///
  /// In zh, this message translates to:
  /// **'蓝莓的蓝，一半来自果皮本身，一半来自表面那层薄薄的白霜。白霜像给果子穿的防晒衣，能挡住最烈的太阳。所以摘蓝莓的时候别把它搓掉——白霜越完整，果子越新鲜。'**
  String get species_lore_blueberry_story;

  /// 物种图鉴 · 大王花一句话介绍（选种卡背面，2026-11-20 新增）
  ///
  /// In zh, this message translates to:
  /// **'比小桌子还大的花'**
  String get species_lore_rafflesia_intro;

  /// 物种图鉴 · 大王花小故事（选种卡背面，2026-11-20 新增）
  ///
  /// In zh, this message translates to:
  /// **'大王花是世界上最大的花之一，一朵就能铺满小桌面。它没有叶子，也不自己晒太阳，而是住在藤蔓里，借藤蔓送来的养分长大。开花时它会散出特别的气味，引来小苍蝇帮它传粉；花期很短，能遇见它盛开可要好好看看哦。'**
  String get species_lore_rafflesia_story;

  /// 物种图鉴 · 火焰花一句话介绍（选种卡背面，2026-11-30 新增）
  ///
  /// In zh, this message translates to:
  /// **'火焰般的花瓣'**
  String get species_lore_flame_flower_intro;

  /// 物种图鉴 · 火焰花小故事（选种卡背面，2026-11-30 新增）
  ///
  /// In zh, this message translates to:
  /// **'火焰花的种子小小的，像一粒藏着火苗的芝麻。它最喜欢暖暖的阳光，太阳去哪儿，它就朝哪儿慢慢长。等花瓣张开，红红橙橙像一小簇安静的火苗——摸上去却是软软的哦。'**
  String get species_lore_flame_flower_story;

  /// 物种图鉴 · 地涌金莲一句话介绍（选种卡背面，2026-11-30 新增）
  ///
  /// In zh, this message translates to:
  /// **'金色苞片层层叠叠像小莲花'**
  String get species_lore_golden_lotus_intro;

  /// 物种图鉴 · 地涌金莲小故事（选种卡背面，2026-11-30 新增）
  ///
  /// In zh, this message translates to:
  /// **'地涌金莲的种子睡在泥土里，喝饱水就慢慢探出嫩芽。它的金黄色苞片一层叠着一层，像一座小莲花宝座。风一吹它就轻轻摇晃，好像在跟小朋友点头打招呼。'**
  String get species_lore_golden_lotus_story;

  /// 物种图鉴 · 仙人掌一句话介绍（选种卡背面，2026-11-30 新增）
  ///
  /// In zh, this message translates to:
  /// **'沙漠里把水存在身体里'**
  String get species_lore_cactus_intro;

  /// 物种图鉴 · 仙人掌小故事（选种卡背面，2026-11-30 新增）
  ///
  /// In zh, this message translates to:
  /// **'仙人掌住在又干又热的沙漠里，那里很少下雨。它把喝到的小水珠悄悄存进胖胖的身体里，慢慢用上好多天。身上的小刺不是坏脾气，是帮它省水、保护自己的「小铠甲」哦。'**
  String get species_lore_cactus_story;

  /// 物种图鉴 · 海葵草一句话介绍（选种卡背面，2026-11-30 新增）
  ///
  /// In zh, this message translates to:
  /// **'水中摇曳像海葵的触手'**
  String get species_lore_anemone_grass_intro;

  /// 物种图鉴 · 海葵草小故事（选种卡背面，2026-11-30 新增）
  ///
  /// In zh, this message translates to:
  /// **'海葵草住在清清的水里，细细的叶子随着水波轻轻摇呀摇，像海葵伸出的小触手。小鱼游过来，它就晃一晃，好像在水里跳舞。它的种子泡在水里发芽，和别的小植物很不一样呢。'**
  String get species_lore_anemone_grass_story;

  /// 物种图鉴 · 未知物种兜底一句话介绍（F147 自 species_lore.dart 迁入）
  ///
  /// In zh, this message translates to:
  /// **'花园里的小植物'**
  String get species_lore_fallback_intro;

  /// 物种图鉴 · 未知物种兜底小故事（F147 自 species_lore.dart 迁入）
  ///
  /// In zh, this message translates to:
  /// **'每种植物都有自己的小故事，等着你去发现哦。'**
  String get species_lore_fallback_story;

  /// 结算页随机夸奖卡话术池 1/20（C49；B4 自 praise_phrases.dart 迁入）
  ///
  /// In zh, this message translates to:
  /// **'真棒！你又专注地完成了一段时光！'**
  String get praise_phrase_1;

  /// No description provided for @praise_phrase_2.
  ///
  /// In zh, this message translates to:
  /// **'太厉害了，向日葵为你开心！'**
  String get praise_phrase_2;

  /// No description provided for @praise_phrase_3.
  ///
  /// In zh, this message translates to:
  /// **'你的专注力又变强了一点点！'**
  String get praise_phrase_3;

  /// No description provided for @praise_phrase_4.
  ///
  /// In zh, this message translates to:
  /// **'坚持就是超能力，你做到了！'**
  String get praise_phrase_4;

  /// No description provided for @praise_phrase_5.
  ///
  /// In zh, this message translates to:
  /// **'今天也是闪闪发光的一天！'**
  String get praise_phrase_5;

  /// No description provided for @praise_phrase_6.
  ///
  /// In zh, this message translates to:
  /// **'了不起！离满罐阳光又近了一步！'**
  String get praise_phrase_6;

  /// No description provided for @praise_phrase_7.
  ///
  /// In zh, this message translates to:
  /// **'你认真起来的样子真好看！'**
  String get praise_phrase_7;

  /// No description provided for @praise_phrase_8.
  ///
  /// In zh, this message translates to:
  /// **'每一次专注，都让你更棒！'**
  String get praise_phrase_8;

  /// No description provided for @praise_phrase_9.
  ///
  /// In zh, this message translates to:
  /// **'向日葵说：谢谢你陪我一起努力！'**
  String get praise_phrase_9;

  /// No description provided for @praise_phrase_10.
  ///
  /// In zh, this message translates to:
  /// **'哇，你比昨天更专注了！'**
  String get praise_phrase_10;

  /// No description provided for @praise_phrase_11.
  ///
  /// In zh, this message translates to:
  /// **'小小的坚持，大大的成长！'**
  String get praise_phrase_11;

  /// No description provided for @praise_phrase_12.
  ///
  /// In zh, this message translates to:
  /// **'你是最棒的小太阳！'**
  String get praise_phrase_12;

  /// No description provided for @praise_phrase_13.
  ///
  /// In zh, this message translates to:
  /// **'完成得真好，给自己一个大大的赞吧！'**
  String get praise_phrase_13;

  /// No description provided for @praise_phrase_14.
  ///
  /// In zh, this message translates to:
  /// **'专注的时刻，就是你发光的时刻！'**
  String get praise_phrase_14;

  /// No description provided for @praise_phrase_15.
  ///
  /// In zh, this message translates to:
  /// **'又收获一份阳光，继续加油哦！'**
  String get praise_phrase_15;

  /// No description provided for @praise_phrase_16.
  ///
  /// In zh, this message translates to:
  /// **'又完成了一次专注挑战，真了不起！'**
  String get praise_phrase_16;

  /// No description provided for @praise_phrase_17.
  ///
  /// In zh, this message translates to:
  /// **'你的努力，向日葵都看在眼里啦！'**
  String get praise_phrase_17;

  /// No description provided for @praise_phrase_18.
  ///
  /// In zh, this message translates to:
  /// **'棒极了！明天也要一起加油呀！'**
  String get praise_phrase_18;

  /// No description provided for @praise_phrase_19.
  ///
  /// In zh, this message translates to:
  /// **'每一分专注，都会开出美丽的花！'**
  String get praise_phrase_19;

  /// No description provided for @praise_phrase_20.
  ///
  /// In zh, this message translates to:
  /// **'你专注的样子，比阳光还耀眼！'**
  String get praise_phrase_20;

  /// No description provided for @parent_settings_section_about.
  ///
  /// In zh, this message translates to:
  /// **'关于与反馈'**
  String get parent_settings_section_about;

  /// No description provided for @parent_settings_version_title.
  ///
  /// In zh, this message translates to:
  /// **'版本'**
  String get parent_settings_version_title;

  /// No description provided for @parent_settings_contact_title.
  ///
  /// In zh, this message translates to:
  /// **'联系开发者'**
  String get parent_settings_contact_title;

  /// No description provided for @parent_settings_contact_sub.
  ///
  /// In zh, this message translates to:
  /// **'有问题、建议或发现 bug，发邮件给我'**
  String get parent_settings_contact_sub;

  /// No description provided for @parent_settings_website_title.
  ///
  /// In zh, this message translates to:
  /// **'官方网站'**
  String get parent_settings_website_title;

  /// No description provided for @parent_settings_website_sub.
  ///
  /// In zh, this message translates to:
  /// **'使用说明、更新记录与隐私政策'**
  String get parent_settings_website_sub;

  /// No description provided for @parent_settings_icp_filing_title.
  ///
  /// In zh, this message translates to:
  /// **'APP 备案号'**
  String get parent_settings_icp_filing_title;

  /// No description provided for @parent_settings_icp_filing_sub.
  ///
  /// In zh, this message translates to:
  /// **'冀ICP备2026053142号-1A'**
  String get parent_settings_icp_filing_sub;

  /// No description provided for @parent_settings_contact_mail_subject.
  ///
  /// In zh, this message translates to:
  /// **'小小葵番茄钟 反馈 v{version}'**
  String parent_settings_contact_mail_subject(String version);

  /// No description provided for @parent_settings_contact_mail_body.
  ///
  /// In zh, this message translates to:
  /// **'请在这行下面写下你遇到的问题或建议：\n\n\n\n——\n版本：{version}\n平台：{platform}'**
  String parent_settings_contact_mail_body(String version, String platform);

  /// No description provided for @parent_settings_open_failed.
  ///
  /// In zh, this message translates to:
  /// **'打不开外部应用，请手动操作：{target}'**
  String parent_settings_open_failed(String target);

  /// No description provided for @garden_pot_locked_hint.
  ///
  /// In zh, this message translates to:
  /// **'这里还能再种更多花！跟爸爸妈妈说说，请他们帮你解锁更多花盆 🌻'**
  String get garden_pot_locked_hint;

  /// No description provided for @weather_sunny.
  ///
  /// In zh, this message translates to:
  /// **'阳光明媚'**
  String get weather_sunny;

  /// No description provided for @weather_breeze.
  ///
  /// In zh, this message translates to:
  /// **'微风'**
  String get weather_breeze;

  /// No description provided for @weather_cloudy.
  ///
  /// In zh, this message translates to:
  /// **'多云'**
  String get weather_cloudy;

  /// No description provided for @weather_overcast.
  ///
  /// In zh, this message translates to:
  /// **'阴天'**
  String get weather_overcast;

  /// No description provided for @weather_light_rain.
  ///
  /// In zh, this message translates to:
  /// **'小雨'**
  String get weather_light_rain;

  /// No description provided for @weather_drought.
  ///
  /// In zh, this message translates to:
  /// **'干旱'**
  String get weather_drought;

  /// No description provided for @weather_wind.
  ///
  /// In zh, this message translates to:
  /// **'大风'**
  String get weather_wind;

  /// No description provided for @weather_cold.
  ///
  /// In zh, this message translates to:
  /// **'极寒'**
  String get weather_cold;

  /// No description provided for @weather_rainstorm.
  ///
  /// In zh, this message translates to:
  /// **'暴雨'**
  String get weather_rainstorm;

  /// No description provided for @garden_weather_hint_sunny.
  ///
  /// In zh, this message translates to:
  /// **'浇浇水，晒晒太阳'**
  String get garden_weather_hint_sunny;

  /// No description provided for @garden_weather_hint_breeze.
  ///
  /// In zh, this message translates to:
  /// **'风很舒服，浇浇水'**
  String get garden_weather_hint_breeze;

  /// No description provided for @garden_weather_hint_cloudy.
  ///
  /// In zh, this message translates to:
  /// **'慢慢长，浇点水'**
  String get garden_weather_hint_cloudy;

  /// No description provided for @garden_weather_hint_overcast.
  ///
  /// In zh, this message translates to:
  /// **'太阳躲起来了'**
  String get garden_weather_hint_overcast;

  /// No description provided for @garden_weather_hint_light_rain.
  ///
  /// In zh, this message translates to:
  /// **'雨在帮忙，少浇点'**
  String get garden_weather_hint_light_rain;

  /// No description provided for @garden_weather_hint_drought.
  ///
  /// In zh, this message translates to:
  /// **'浇水'**
  String get garden_weather_hint_drought;

  /// No description provided for @garden_weather_hint_rainstorm.
  ///
  /// In zh, this message translates to:
  /// **'施肥'**
  String get garden_weather_hint_rainstorm;

  /// No description provided for @garden_weather_banner_todo_drought.
  ///
  /// In zh, this message translates to:
  /// **'今天很干，给花浇点水，再搭个遮阳棚吧'**
  String get garden_weather_banner_todo_drought;

  /// No description provided for @garden_weather_banner_todo_wind.
  ///
  /// In zh, this message translates to:
  /// **'今天风大，立一块挡风板护住花'**
  String get garden_weather_banner_todo_wind;

  /// No description provided for @garden_weather_banner_todo_cold.
  ///
  /// In zh, this message translates to:
  /// **'今天很冷，给花盖上保温棚吧'**
  String get garden_weather_banner_todo_cold;

  /// No description provided for @garden_weather_banner_todo_rainstorm.
  ///
  /// In zh, this message translates to:
  /// **'今天下暴雨，施点肥 + 搭个遮雨棚'**
  String get garden_weather_banner_todo_rainstorm;

  /// No description provided for @garden_weather_banner_done_drought.
  ///
  /// In zh, this message translates to:
  /// **'浇好啦，花喝饱了 👍'**
  String get garden_weather_banner_done_drought;

  /// No description provided for @garden_weather_banner_done_wind.
  ///
  /// In zh, this message translates to:
  /// **'挡风板立好了 👍'**
  String get garden_weather_banner_done_wind;

  /// No description provided for @garden_weather_banner_done_cold.
  ///
  /// In zh, this message translates to:
  /// **'盖好被子啦，暖暖的 👍'**
  String get garden_weather_banner_done_cold;

  /// No description provided for @garden_weather_banner_done_rainstorm.
  ///
  /// In zh, this message translates to:
  /// **'遮雨棚搭好啦 👍'**
  String get garden_weather_banner_done_rainstorm;

  /// 天气对话框孩子视角引导（第六批）。浇水额度 = kWeatherDefaultWaterQuota(3)/kWeatherDefaultFertilizeQuota(1)
  ///
  /// In zh, this message translates to:
  /// **'阳光满满，花儿长得快！'**
  String get garden_weather_guide_sunny;

  /// No description provided for @garden_weather_guide_breeze.
  ///
  /// In zh, this message translates to:
  /// **'微风轻轻吹，照顾花儿的好日子~'**
  String get garden_weather_guide_breeze;

  /// kWeatherCloudyWaterFactor(0.95) < 1 ⇒ 喝水慢，额度仍为默认 3
  ///
  /// In zh, this message translates to:
  /// **'凉凉的，花儿喝水慢，少浇一点哦。'**
  String get garden_weather_guide_cloudy;

  /// kWeatherOvercastWaterFactor(0.90) < 1 ⇒ 喝水慢，额度仍为默认 3
  ///
  /// In zh, this message translates to:
  /// **'阴天，花儿不怎么渴，少浇点水。'**
  String get garden_weather_guide_overcast;

  /// 数字对应 kWeatherLightRainWaterQuota = 1（额度背景说明，不是完成条件）
  ///
  /// In zh, this message translates to:
  /// **'小雨帮浇花，浇一次就够啦。'**
  String get garden_weather_guide_light_rain;

  /// done 判据 = 仅买棚 kWeatherShelterRefTypeShade（第八批玄参拍板「买棚即 done」，浇水门槛已删）；浇水只作背景提醒（浇水额度常量照旧）。B13.18 合并句：与买棚收益行去重（收益行已删），收益并入正文
  ///
  /// In zh, this message translates to:
  /// **'太晒太干啦，搭上遮阳棚，植物成长进度会受到保护。'**
  String get garden_weather_guide_drought;

  /// done 判据 = 仅 kWeatherShelterRefTypeWind（买棚即 done，第八批）。B13.18 合并句：与买棚收益行去重（收益行已删）
  ///
  /// In zh, this message translates to:
  /// **'风好大呀，搭上挡风板，植物成长进度会受到保护。'**
  String get garden_weather_guide_wind;

  /// done 判据 = 仅 kWeatherShelterRefTypeWarm（买棚即 done，第八批）。B13.18 合并句（玄参原话「要上冻啦，搭上保温棚，植物成长进度会受到保护」）：与买棚收益行去重（收益行已删）
  ///
  /// In zh, this message translates to:
  /// **'要上冻啦，搭上保温棚，植物成长进度会受到保护。'**
  String get garden_weather_guide_cold;

  /// 数字对应 kWeatherRainstormWaterQuota = 0（不浇水的背景说明，不是完成条件）+ done 判据 = 仅 kWeatherShelterRefTypeRain（买棚即 done，第八批：施肥门槛已删）。B13.18 合并句：与买棚收益行去重（收益行已删）；「不用浇水」由浇水额度 0 + 按钮禁用态自明，不再写进句子
  ///
  /// In zh, this message translates to:
  /// **'暴雨来啦，搭上遮雨棚，植物成长进度会受到保护。'**
  String get garden_weather_guide_rainstorm;

  /// 天气对话框「今天对成长的影响」行（第十批 2026-11-08 玄参：每天浇水但进度不一样，孩子会迷茫）。🔴 只写**方向**、不写倍率；方向依据常量：g=kWeatherSunnyGrowthFactor(1.05) > 1 ⇒ 更快，w=kWeatherSunnyWaterFactor(1.10) > 1 ⇒ 浇水更管用，f=kWeatherSunnyFertilizeFactor(1.05) > 1。改乘数必同步改本句方向。
  ///
  /// In zh, this message translates to:
  /// **'今天花儿长得更快哦！'**
  String get garden_weather_growth_sunny;

  /// g=kWeatherBreezeGrowthFactor(1.02) > 1 ⇒ 略快；w/f 均 1.00 ⇒ 浇水施肥与平时一样（不写进句子，避免误导）。
  ///
  /// In zh, this message translates to:
  /// **'花儿长得比平时快一点点～'**
  String get garden_weather_growth_breeze;

  /// g=kWeatherCloudyGrowthFactor(0.96) < 1 ⇒ 略慢（w=0.95 / f=0.98 同样 <1，方向一致）。
  ///
  /// In zh, this message translates to:
  /// **'花儿长得慢一点点。'**
  String get garden_weather_growth_cloudy;

  /// g=kWeatherOvercastGrowthFactor(0.93) < 1 ⇒ 略慢（w=0.90 / f=0.95 同样 <1）。
  ///
  /// In zh, this message translates to:
  /// **'花儿长得慢一点点。'**
  String get garden_weather_growth_overcast;

  /// g=kWeatherLightRainGrowthFactor(1.03) > 1 ⇒ 略快（温和 5 种里唯一「下雨还更快」的一档）；后半句对应 kWeatherLightRainWaterQuota = 1，不是完成条件。
  ///
  /// In zh, this message translates to:
  /// **'花儿长得快一点点。'**
  String get garden_weather_growth_light_rain;

  /// g=kWeatherDroughtGrowthFactor(0.20) ⇒ 几乎停长（极端最狠的一档）；w=kWeatherDroughtWaterFactor(3.00) > 1 ⇒ 浇水是最强正反馈。两句方向必须与常量一致，不得为「好听」写反。
  ///
  /// In zh, this message translates to:
  /// **'花儿几乎不长，浇水最管用！'**
  String get garden_weather_growth_drought;

  /// g=kWeatherWindGrowthFactor(0.95) < 1 ⇒ 略慢（w=0.90 / f=0.80 同样 <1）；后半句只提「安心」，不承诺加成长。
  ///
  /// In zh, this message translates to:
  /// **'花儿长得慢一点点。'**
  String get garden_weather_growth_wind;

  /// g=kWeatherColdGrowthFactor(0.85) < 1 ⇒ 慢；f=kWeatherColdFertilizeFactor(1.50) > 1（极端里唯一的高倍施肥）⇒ 「施肥最管用」。B13.17 精简（玄参「文字太多，只写重点」）：只保 g/f 两个方向，w=1.10 略正不再写进句子（不提 ≠ 写反，方向仍一致）。
  ///
  /// In zh, this message translates to:
  /// **'有点冷，花儿长得慢一点，施肥最管用哦！'**
  String get garden_weather_growth_cold;

  /// g=kWeatherRainstormGrowthFactor(0.80) < 1 ⇒ 慢；kWeatherRainstormWaterQuota = 0 + kWeatherRainstormWaterBonusPp(1pp) ⇒ 雨水代劳（不能说「浇水」）；f=kWeatherRainstormFertilizeFactor(0.30) 但仍要施一次肥（施肥门槛不在 done 判据里）。
  ///
  /// In zh, this message translates to:
  /// **'花儿长得慢一些，记得施肥哦。'**
  String get garden_weather_growth_rainstorm;

  /// 天气对话框 done 态额外动作提醒（第九批 2026-11-07 玄参原话）。仅 done 态 + 动作未完成时显示：干旱日当日浇水 ≥1 次后消失（大风/极寒买棚即全部完成，无此行）
  ///
  /// In zh, this message translates to:
  /// **'植物极度口渴，记得多浇水哦'**
  String get garden_weather_action_drought;

  /// 天气对话框 done 态额外动作提醒（第九批）。仅 done 态 + 动作未完成时显示：暴雨日当日施肥 ≥1 次后消失
  ///
  /// In zh, this message translates to:
  /// **'雨水替你浇花啦，记得施一次肥哦'**
  String get garden_weather_action_rainstorm;

  /// No description provided for @garden_weather_protected.
  ///
  /// In zh, this message translates to:
  /// **'已获保护'**
  String get garden_weather_protected;

  /// No description provided for @garden_weather_dialog_close.
  ///
  /// In zh, this message translates to:
  /// **'知道啦'**
  String get garden_weather_dialog_close;

  /// No description provided for @garden_weather_dialog_tomorrow.
  ///
  /// In zh, this message translates to:
  /// **'明天 · {name}'**
  String garden_weather_dialog_tomorrow(String name);

  /// No description provided for @garden_shelter_shade.
  ///
  /// In zh, this message translates to:
  /// **'遮阳棚'**
  String get garden_shelter_shade;

  /// No description provided for @garden_shelter_rain.
  ///
  /// In zh, this message translates to:
  /// **'遮雨棚'**
  String get garden_shelter_rain;

  /// No description provided for @garden_shelter_wind.
  ///
  /// In zh, this message translates to:
  /// **'挡风板'**
  String get garden_shelter_wind;

  /// No description provided for @garden_shelter_warm.
  ///
  /// In zh, this message translates to:
  /// **'保温棚'**
  String get garden_shelter_warm;

  /// No description provided for @garden_shelter_confirm_title.
  ///
  /// In zh, this message translates to:
  /// **'要搭{name}吗？'**
  String garden_shelter_confirm_title(String name);

  /// No description provided for @garden_shelter_confirm_message.
  ///
  /// In zh, this message translates to:
  /// **'搭上它，今天的花就不怕啦。棚只管今天，明天要重新搭。'**
  String get garden_shelter_confirm_message;

  /// No description provided for @garden_shelter_confirm_ok.
  ///
  /// In zh, this message translates to:
  /// **'搭起来'**
  String get garden_shelter_confirm_ok;

  /// No description provided for @garden_shelter_row_cost.
  ///
  /// In zh, this message translates to:
  /// **'本次花费'**
  String get garden_shelter_row_cost;

  /// No description provided for @garden_shelter_done.
  ///
  /// In zh, this message translates to:
  /// **'已搭好'**
  String get garden_shelter_done;

  /// No description provided for @garden_shelter_already.
  ///
  /// In zh, this message translates to:
  /// **'今天已经搭好啦 👍'**
  String get garden_shelter_already;

  /// No description provided for @garden_shelter_bought_shade.
  ///
  /// In zh, this message translates to:
  /// **'遮阳棚搭好啦 👍'**
  String get garden_shelter_bought_shade;

  /// No description provided for @garden_shelter_bought_rain.
  ///
  /// In zh, this message translates to:
  /// **'遮雨棚搭好啦 👍'**
  String get garden_shelter_bought_rain;

  /// No description provided for @garden_shelter_bought_wind.
  ///
  /// In zh, this message translates to:
  /// **'挡风板立好啦 👍'**
  String get garden_shelter_bought_wind;

  /// No description provided for @garden_shelter_bought_warm.
  ///
  /// In zh, this message translates to:
  /// **'保温棚盖好啦 👍'**
  String get garden_shelter_bought_warm;

  /// 玩法说明「花园天气」小节标题。玄参 2026-11-08（第十一批）：玩法里面要增加对天气的介绍
  ///
  /// In zh, this message translates to:
  /// **'花园天气'**
  String get garden_help_weather_intro_title;

  /// 花园天气的通俗介绍（面向孩子）：晴/阴生长快慢、小雨浇水额度 1 次、暴雨雨水代劳、极端 4 种买保护道具即完成、右上角天气图标可查看今日天气。🔴 事实必须与 weather_system.dart 一致，改 PRD 参数须同步本段
  ///
  /// In zh, this message translates to:
  /// **'花园每天都有不一样的天气。晴天花儿长得快，阴天会慢一点；小雨会帮忙浇花，浇一次水就够啦，暴雨天雨水代劳，不用你浇水。遇到干旱、大风、极寒、暴雨这些极端天气也别担心——点右上角的天气图标，买好保护道具就完成保护啦。想知道今天是什么天气，点一下右上角的天气图标就知道啦！'**
  String get garden_help_weather_intro_body;

  /// No description provided for @garden_help_weather_title.
  ///
  /// In zh, this message translates to:
  /// **'天气'**
  String get garden_help_weather_title;

  /// No description provided for @garden_help_weather_body.
  ///
  /// In zh, this message translates to:
  /// **'花园每天有一种天气。遇上干旱、大风、极寒、暴雨，花会难受一点——花 10 ☀ 搭上对应的棚，今天就不会被扣成长。棚只管今天。'**
  String get garden_help_weather_body;

  /// No description provided for @parent_editor_section_basic.
  ///
  /// In zh, this message translates to:
  /// **'基本信息'**
  String get parent_editor_section_basic;

  /// No description provided for @parent_editor_section_focus_reward.
  ///
  /// In zh, this message translates to:
  /// **'专注与奖励'**
  String get parent_editor_section_focus_reward;

  /// No description provided for @parent_editor_section_repeat.
  ///
  /// In zh, this message translates to:
  /// **'重复'**
  String get parent_editor_section_repeat;

  /// No description provided for @parent_editor_section_redeem.
  ///
  /// In zh, this message translates to:
  /// **'兑换规则'**
  String get parent_editor_section_redeem;

  /// No description provided for @garden_care_water_disabled_rainstorm.
  ///
  /// In zh, this message translates to:
  /// **'今天下暴雨，雨水帮你浇好啦，不用再浇～'**
  String get garden_care_water_disabled_rainstorm;

  /// No description provided for @garden_care_water_disabled_light_rain.
  ///
  /// In zh, this message translates to:
  /// **'今天只有小雨，浇一次就够啦～'**
  String get garden_care_water_disabled_light_rain;

  /// No description provided for @garden_care_water_disabled_quota.
  ///
  /// In zh, this message translates to:
  /// **'今天已经浇够啦，明天再来～'**
  String get garden_care_water_disabled_quota;

  /// No description provided for @garden_care_fertilize_disabled_quota.
  ///
  /// In zh, this message translates to:
  /// **'今天已经施过肥啦，明天再来～'**
  String get garden_care_fertilize_disabled_quota;

  /// No description provided for @garden_batch_none_water_rainstorm.
  ///
  /// In zh, this message translates to:
  /// **'雨已经把花浇过啦，今天不用一键浇水'**
  String get garden_batch_none_water_rainstorm;

  /// 花园守卫：偷菜贼「馋光鼠」的展示名（ARB 唯一来源，domain 层零 CJK）
  ///
  /// In zh, this message translates to:
  /// **'馋光鼠'**
  String get guard_thief_name_sun_rat;

  /// 花园守卫：偷菜贼「食叶虫」的展示名
  ///
  /// In zh, this message translates to:
  /// **'食叶虫'**
  String get guard_thief_name_leaf_bug;

  /// 花园守卫：偷菜贼「贪婪鼬」的展示名
  ///
  /// In zh, this message translates to:
  /// **'贪婪鼬'**
  String get guard_thief_name_sneak_thief;

  /// 花园守卫：掉落「浇水券」的展示名
  ///
  /// In zh, this message translates to:
  /// **'浇水券'**
  String get guard_drop_name_water_voucher;

  /// 花园守卫：掉落「劳动券」的展示名
  ///
  /// In zh, this message translates to:
  /// **'劳动券'**
  String get guard_drop_name_labor_voucher;

  /// 花园守卫：掉落「施肥券」的展示名
  ///
  /// In zh, this message translates to:
  /// **'施肥券'**
  String get guard_drop_name_fertilize_voucher;

  /// B13.20：掉落「专注加餐券」（被动券，专注结算生效）的展示名
  ///
  /// In zh, this message translates to:
  /// **'专注加餐券'**
  String get guard_drop_name_focus_meal;

  /// B13.20：掉落「专注放大券」（被动券，专注结算生效）的展示名
  ///
  /// In zh, this message translates to:
  /// **'专注放大券'**
  String get guard_drop_name_focus_boost;

  /// 花园守卫：掉落「免费浇水券」（单株单次）的展示名
  ///
  /// In zh, this message translates to:
  /// **'免费浇水券'**
  String get guard_drop_name_free_water;

  /// 花园守卫：掉落「免费施肥券」（单株单次，最稀有）的展示名
  ///
  /// In zh, this message translates to:
  /// **'免费施肥券'**
  String get guard_drop_name_free_fertilize;

  /// 花园守卫：掉落「免费浇水券（3 次）」（当日3次单盆免费浇水）的展示名；🔴 不用「×」号（V3-5 文案口径禁 ×）
  ///
  /// In zh, this message translates to:
  /// **'免费浇水券（3 次）'**
  String get guard_drop_name_free_water_3;

  /// 花园守卫：掉落「免费施肥券（2 次）」（当日2次单盆免费施肥）的展示名
  ///
  /// In zh, this message translates to:
  /// **'免费施肥券（2 次）'**
  String get guard_drop_name_free_fertilize_2;

  /// 今日页守卫胶囊：待处理态（无能量、余额够 ⇒ 需先弹确认卡）
  ///
  /// In zh, this message translates to:
  /// **'偷菜贼来了，现在赶跑它吧'**
  String get guard_pill_pending;

  /// 今日页守卫胶囊：待处理态（有专注能量 ⇒ 点击直接开战、免费）
  ///
  /// In zh, this message translates to:
  /// **'用专注能量赶跑它（免费）'**
  String get guard_pill_pending_free;

  /// 今日页守卫胶囊：战斗中（不可点）
  ///
  /// In zh, this message translates to:
  /// **'守卫正在赶走它…'**
  String get guard_pill_fighting;

  /// 今日页守卫胶囊：今天已守住（不可点）
  ///
  /// In zh, this message translates to:
  /// **'今天的菜守住了'**
  String get guard_pill_claimed;

  /// 今日页守卫胶囊：余额不足提示（n = 还差多少阳光）。本批未上屏，第四批调试面板用
  ///
  /// In zh, this message translates to:
  /// **'还差 {n} 阳光'**
  String guard_pill_no_balance(int n);

  /// 今日页守卫：没玩过（0 能量 0 余额）点「开始守卫」时的开战前提示。focus 复用 task_action_focus（去专注），cost 复用 kGuardPayCost
  ///
  /// In zh, this message translates to:
  /// **'没有能量点，也没有 {cost} 阳光，先{focus}获得能量或阳光吧'**
  String guard_no_battle_resource_hint(int cost, String focus);

  /// 今日页守卫胶囊：小小葵顶班（无能量且余额 < kGuardFreeRideBalance，当天免罚、不可点）
  ///
  /// In zh, this message translates to:
  /// **'向日葵战士自己顶班，今天不用管'**
  String get guard_pill_free_ride;

  /// 守卫战 v2 场景卡 L3：待处理态的主按钮（pendingFree / pendingPaid 两态共用；付费确认卡由页面负责）
  ///
  /// In zh, this message translates to:
  /// **'开始守卫'**
  String get guard_scene_start;

  /// 守卫战 v2 场景卡 L3：claimed（战斗胜利且奖励已收下）态右簇徽标文本（B13：旗子下面这行字，玄参指定「成功守卫」）
  ///
  /// In zh, this message translates to:
  /// **'成功守卫'**
  String get guard_scene_done;

  /// 守卫战 v2 场景卡 L3：战斗中（fighting）态的占位按钮文案（B2 渲染、B3 接战斗层；强杀重进 = 同 seed 重跑）
  ///
  /// In zh, this message translates to:
  /// **'继续守卫'**
  String get guard_scene_continue;

  /// 守卫战 v2 教学浮层 A：标题（每天首次进战斗前展示一次）
  ///
  /// In zh, this message translates to:
  /// **'守卫怎么玩？'**
  String get guard_tutorial_title;

  /// 守卫战 v2 教学浮层 A：主文案（PRD §6 玄参已写好的口径，逐字使用）
  ///
  /// In zh, this message translates to:
  /// **'认真专注满 15 分钟，就能攒 1 个能量点，一天最多攒 2 个。有能量点，向日葵战士就能免费出击，帮你赶跑偷菜的怪物！战斗中，点击屏幕上的阳光胶囊，就能帮助向日葵战士发动攻击，赶跑偷菜的怪物！'**
  String get guard_tutorial_body;

  /// 守卫战 v2 教学浮层 A：次文案（cost = kGuardPayCost，不从文案里写死 5）
  ///
  /// In zh, this message translates to:
  /// **'没有能量点也可以花 {cost} 个阳光请战士帮忙哦。'**
  String guard_tutorial_paid_hint(int cost);

  /// 守卫战 v2 教学浮层 A：确认按钮（点击后关闭并标记 tutorialSeen）
  ///
  /// In zh, this message translates to:
  /// **'知道了'**
  String get guard_tutorial_ok;

  /// 守卫战 v2 教学气泡 C：点按能量点弹出（可反复重看；PRD §6 玄参已写好的口径）
  ///
  /// In zh, this message translates to:
  /// **'专注满 15 分钟 = 1 个能量点，每天最多 2 个'**
  String get guard_energy_bubble;

  /// 守卫战 v2 L4 战斗层：Victory（已出场怪全灭、提前收场）横幅
  ///
  /// In zh, this message translates to:
  /// **'怪物全赶跑了！'**
  String get guard_battle_victory_banner;

  /// 守卫战 v2 L4 战斗层：Retreat（30s 窗口到点）横幅；已偷不回滚
  ///
  /// In zh, this message translates to:
  /// **'时间到，剩下的怪物撤退了'**
  String get guard_battle_retreat_banner;

  /// 守卫战 B13.15 首株说明卡：标题（种下第一个植物后回今日页弹一次）
  ///
  /// In zh, this message translates to:
  /// **'花园守卫来啦！'**
  String get guard_first_plant_title;

  /// 守卫战 B13.15 首株说明卡：正文（按钮复用 guard_tutorial_ok「知道了」）
  ///
  /// In zh, this message translates to:
  /// **'花园里有了新的植物，听说会有小动物想来偷吃。不过别担心——向日葵战士会帮你守护花园的！'**
  String get guard_first_plant_body;

  /// 宝箱演出（Guard-B13.11）：普通宝箱名（读屏 label / 结算卡角标用）
  ///
  /// In zh, this message translates to:
  /// **'宝箱'**
  String get guard_chest_name_normal;

  /// 宝箱演出（Guard-B13.11）：高级宝箱名（角标 + 读屏 label）
  ///
  /// In zh, this message translates to:
  /// **'高级宝箱'**
  String get guard_chest_name_premium;

  /// 宝箱演出：宝箱下方的点击提示（无倒计时数字——8s 自动开是惊喜不是压力）；同时作为读屏 button label
  ///
  /// In zh, this message translates to:
  /// **'点一下打开'**
  String get guard_chest_tap_hint;

  /// 调试面板（仅 kDebugMode）：宝箱档位覆盖 = 自动。🔴 住在 ARB 而不是代码字面量：guard_debug_script.dart 有一条「剥注释后零 CJK」的 QA 探针，调试文案也不许硬编码中文
  ///
  /// In zh, this message translates to:
  /// **'宝箱档位：自动（跟随当日落盘档位）'**
  String get guard_debug_chest_tier_auto;

  /// 调试面板（仅 kDebugMode）：强制播普通宝箱动画（不影响任何奖励数值）
  ///
  /// In zh, this message translates to:
  /// **'宝箱档位：强制普通（只换演出，奖励仍按当日落盘值）'**
  String get guard_debug_chest_tier_normal;

  /// 调试面板（仅 kDebugMode）：强制播高级宝箱动画（不影响任何奖励数值）
  ///
  /// In zh, this message translates to:
  /// **'宝箱档位：强制高级（只换演出，奖励仍按当日落盘值）'**
  String get guard_debug_chest_tier_premium;

  /// 结算卡（Guard-B13.11）：高级宝箱专属小字——说明阳光翻倍（显示的数字已是翻倍后的到账额）
  ///
  /// In zh, this message translates to:
  /// **'高级宝箱 ×2'**
  String get guard_result_premium_chest;

  /// 结算卡（Guard-B13.11）：碎片奖励卡名称（数量用 +N 显示在图下）
  ///
  /// In zh, this message translates to:
  /// **'植物碎片'**
  String get guard_result_reward_fragment;

  /// 结算卡（Guard-B13.11）：种子奖励卡的兜底名称（物种 id 未知时才用；正常走 guard_result_seed 拼物种名）
  ///
  /// In zh, this message translates to:
  /// **'种子'**
  String get guard_result_reward_seed;

  /// 结算卡（Guard-B13.11）：种子奖励卡名称（species = shared_species_* 的物种名译文；数量用 ×1 显示）
  ///
  /// In zh, this message translates to:
  /// **'{species}种子'**
  String guard_result_seed(String species);

  /// 结算卡标题（🔴 2026-11-12 玄参裁定：怪物同场交叉后不再指名具体怪种，改通用文案）
  ///
  /// In zh, this message translates to:
  /// **'花园守卫成功，赶走了贪吃的小动物'**
  String get guard_result_title;

  /// 结算卡标题·失败态（🔴 B13.27 增量 C120-13，2026-11-16 玄参拍板「惩罚必达」：未开火场阳光卡恒 −3 且标题改失败文案，不再误导孩子「守卫成功」；仅未开火场渲染）
  ///
  /// In zh, this message translates to:
  /// **'守卫失败，怪物偷走了阳光！'**
  String get guard_result_title_defeat;

  /// 结算卡：必得阳光到账（sun = 本次 winSun）
  ///
  /// In zh, this message translates to:
  /// **'拿回 {sun} 阳光'**
  String guard_result_gain(int sun);

  /// 结算卡（守卫战 v2 B4）：本场被偷的阳光（sun = recordBattleTheft 的账本实扣额；0 时整行不渲染，卡面 N 恒 == 账本 guard_stolen 行）。B13.26（玄参 2026-11-16）：加「了」更口语；图标换成馋光鼠静态首帧
  ///
  /// In zh, this message translates to:
  /// **'被偷菜贼偷走了 {sun} 阳光'**
  String guard_result_stolen(int sun);

  /// 阳光胶囊点击教学（B13.26，玄参 2026-11-16：前 3 场战斗在胶囊上方显示引导气泡，首次点击即消失；孩子并不了解阳光胶囊是哪个）
  ///
  /// In zh, this message translates to:
  /// **'点这个阳光胶囊，帮向日葵战士发射阳光打跑小偷！'**
  String get guard_pill_teach_text;

  /// 结算卡：有掉落时的券名（drop = guard_drop_name_* 的译文）
  ///
  /// In zh, this message translates to:
  /// **'还捡到 {drop}'**
  String guard_result_drop(String drop);

  /// 结算卡：掉落档为 none 时的说明（保底阳光照给；B13.2 玄参：「没有掉落就随便写一些」——沿用本句）
  ///
  /// In zh, this message translates to:
  /// **'这次什么都没捡到，但菜保住了'**
  String get guard_result_nothing;

  /// 结算卡：有 buff 增益券时的奖励说明（B13.2 玄参拍板：不再算账——旧「花了 N 阳光拿回 N 阳光券还能省 N 阳光」比较行于本轮移除，guard_result_compare 同步退役）
  ///
  /// In zh, this message translates to:
  /// **'恭喜获得稀有奖励！'**
  String get guard_result_rare;

  /// 结算卡（B13）：奖励卡区的分组标题（下面是阳光卡 + 券卡）
  ///
  /// In zh, this message translates to:
  /// **'战斗奖励'**
  String get guard_result_rewards;

  /// 结算卡（B13）：阳光奖励卡的名称行（数量用 +N 显示在图下）
  ///
  /// In zh, this message translates to:
  /// **'阳光'**
  String get guard_result_reward_sun;

  /// 守卫战 v2（B13）：点场景卡左侧房子打开玩法说明弹窗的读屏文案
  ///
  /// In zh, this message translates to:
  /// **'查看玩法说明'**
  String get guard_intro_open;

  /// 守卫战 v2（B13）：玩法说明弹窗标题
  ///
  /// In zh, this message translates to:
  /// **'花园守卫怎么玩'**
  String get guard_intro_title;

  /// 守卫战 v2（B13）：玩法说明弹窗「怎么打」小节标题
  ///
  /// In zh, this message translates to:
  /// **'怎么打'**
  String get guard_intro_howto_title;

  /// 守卫战 v2（B13.5）：玩法说明弹窗「怎么打」正文（🔴 玄参：必须写明「点阳光胶囊帮战士发射子弹」，否则用户以为是自动攻击）
  ///
  /// In zh, this message translates to:
  /// **'点「开始守卫」派出向日葵战士，再点击右上方的阳光胶囊，帮战士发射阳光子弹，在小怪碰到菜之前把它们全部打跑！'**
  String get guard_intro_howto_body;

  /// 守卫战 v2（B13.3）：玩法说明弹窗「能量点是什么」小节标题
  ///
  /// In zh, this message translates to:
  /// **'能量点是什么'**
  String get guard_intro_energy_title;

  /// 守卫战 v2（B13.8 档位制）：能量点正文·免费档（🔴 15 分钟 = 1 个、免费一天最多 1 个；付费档另有 body_premium）
  ///
  /// In zh, this message translates to:
  /// **'能量点是你今天专注赢来的免费出战次数——认真专注满 15 分钟攒 1 个，免费一天最多 1 个。没有能量点也能守卫——花 10 阳光请战士出战就行。'**
  String get guard_intro_energy_body_free;

  /// 守卫战 v2（B13.8 档位制）：能量点正文·完整版档（🔴 一天最多 2 个，与 kGuardEnergyDailyMaxPremium 一致）
  ///
  /// In zh, this message translates to:
  /// **'能量点是你今天专注赢来的免费出战次数——认真专注满 15 分钟攒 1 个，一天最多 2 个。没有能量点也能守卫——花 10 阳光请战士出战就行。'**
  String get guard_intro_energy_body_premium;

  /// 守卫战 v2（B13.8 / C81）：免费档点锁标能量点弹出的提示卡正文（只提示、不跳转，孩子端无购买入口；🔴 B13.9 措辞统一「完整版」，不叫会员，锁标下的小字已删）
  ///
  /// In zh, this message translates to:
  /// **'完整版每天有 2 颗能量点哦'**
  String get guard_energy_locked_hint;

  /// 守卫战 v2（B13）：玩法说明弹窗奖励小节标题
  ///
  /// In zh, this message translates to:
  /// **'打赢有什么'**
  String get guard_intro_reward_title;

  /// 守卫战 v2（B13.3）：奖励正文，强调随机掉落道具券及其用途
  ///
  /// In zh, this message translates to:
  /// **'赶走小怪能拿到阳光奖励；运气好的话，还会随机掉落花园道具券（浇水券、施肥券……），帮你把花园护理得更好。'**
  String get guard_intro_reward_body;

  /// 守卫战 v2（B13.3）：玩法说明弹窗「今天不打会怎样」小节标题
  ///
  /// In zh, this message translates to:
  /// **'今天不打会怎样'**
  String get guard_intro_risk_title;

  /// 守卫战 v2（B13.3）：不打守卫的后果（次日结算真的扣）
  ///
  /// In zh, this message translates to:
  /// **'小怪会一直往菜地逼近。今天不打的话，被偷走的阳光和成长进度，第二天打开花园时就会真的扣掉——所以每天都要记得回来守卫哦！'**
  String get guard_intro_risk_body;

  /// 守卫战 v2（B13.4）：次日结算报告弹窗标题（昨天 pending 没打 ⇒ expire() 静默扣了阳光/成长后，首次刷新今日页时弹出告知）
  ///
  /// In zh, this message translates to:
  /// **'昨晚小怪来过了'**
  String get guard_settle_title;

  /// 结算报告：被偷阳光一行（n = sunStolen，intPlaces）
  ///
  /// In zh, this message translates to:
  /// **'小怪偷走了 {n} 阳光。'**
  String guard_settle_body_sun(int n);

  /// 结算报告：成长被偷一行（n = 实际被扣到的株数 growthTargets）
  ///
  /// In zh, this message translates to:
  /// **'{n} 棵植物的成长被偷吃了一些。'**
  String guard_settle_body_growth(int n);

  /// 结算报告：fighting 补发分支（打赢但没收奖励 ⇒ expire 补发 winSun）
  ///
  /// In zh, this message translates to:
  /// **'你昨天打赢了小怪——已经帮你把 {n} 阳光奖励收进账啦。'**
  String guard_settle_body_win(int n);

  /// 结算报告：结尾引导语
  ///
  /// In zh, this message translates to:
  /// **'今天记得回来守卫菜园哦！'**
  String get guard_settle_foot;

  /// 结算报告：确认按钮
  ///
  /// In zh, this message translates to:
  /// **'知道了'**
  String get guard_settle_ok;

  /// 守卫战 v2（B13.5）：buff 券卡名（GuardBuffChip 卡面图上方/下方的券名）
  ///
  /// In zh, this message translates to:
  /// **'浇水卡券'**
  String get guard_voucher_name_water;

  /// B13.5：buff 券卡名
  ///
  /// In zh, this message translates to:
  /// **'劳动卡券'**
  String get guard_voucher_name_labor;

  /// B13.5：buff 券卡名
  ///
  /// In zh, this message translates to:
  /// **'施肥卡券'**
  String get guard_voucher_name_fertilize;

  /// B13.5：buff 券卡名（无专属美术，复用浇水卡面）
  ///
  /// In zh, this message translates to:
  /// **'免费浇水卡券'**
  String get guard_voucher_name_free_water;

  /// B13.5：buff 券卡名（无专属美术，复用施肥卡面）
  ///
  /// In zh, this message translates to:
  /// **'免费施肥卡券'**
  String get guard_voucher_name_free_fertilize;

  /// 守卫战 v2（B13.5）：buff 券增益描述（玄参：「下面写清楚 buff 增益，如今日浇水可减少1阳光消耗」，中英可切换）
  ///
  /// In zh, this message translates to:
  /// **'今日浇水每次可减少 1 阳光消耗'**
  String get guard_voucher_desc_water;

  /// B13.5：buff 券增益描述
  ///
  /// In zh, this message translates to:
  /// **'今日除草除虫每次可多赚 1 阳光'**
  String get guard_voucher_desc_labor;

  /// B13.5：buff 券增益描述
  ///
  /// In zh, this message translates to:
  /// **'今日施肥每次可减少 2 阳光消耗'**
  String get guard_voucher_desc_fertilize;

  /// B13.20：buff 券增益描述（「前 N 次免费」，批量按盆计数；旧「任选一盆」口径废除）
  ///
  /// In zh, this message translates to:
  /// **'今日第 1 次浇水完全免费'**
  String get guard_voucher_desc_free_water;

  /// B13.20：buff 券增益描述（「前 N 次免费」）
  ///
  /// In zh, this message translates to:
  /// **'今日第 1 次施肥完全免费'**
  String get guard_voucher_desc_free_fertilize;

  /// B13.19：buff 券卡名（当日 3 次免费浇水；无专属美术，复用浇水卡面）；🔴 不用「×」号（V3-5 文案口径禁 ×）
  ///
  /// In zh, this message translates to:
  /// **'免费浇水卡券（3 次）'**
  String get guard_voucher_name_free_water_3;

  /// B13.19：buff 券卡名（当日 2 次免费施肥；无专属美术，复用施肥卡面）
  ///
  /// In zh, this message translates to:
  /// **'免费施肥卡券（2 次）'**
  String get guard_voucher_name_free_fertilize_2;

  /// B13.20：buff 券增益描述（「前 N 次免费」，批量按盆计数）
  ///
  /// In zh, this message translates to:
  /// **'今日前 3 次浇水完全免费'**
  String get guard_voucher_desc_free_water_3;

  /// B13.20：buff 券增益描述（「前 N 次免费」，批量按盆计数）
  ///
  /// In zh, this message translates to:
  /// **'今日前 2 次施肥完全免费'**
  String get guard_voucher_desc_free_fertilize_2;

  /// B13.20：buff 券卡名（被动券：当日累计专注满 15 分钟额外 +10 阳光；无专属美术，复用浇水卡面）
  ///
  /// In zh, this message translates to:
  /// **'专注加餐卡券'**
  String get guard_voucher_name_focus_meal;

  /// B13.20：buff 券卡名（被动券：当日每场专注结算阳光 +20%）
  ///
  /// In zh, this message translates to:
  /// **'专注放大卡券'**
  String get guard_voucher_name_focus_boost;

  /// B13.20：buff 券增益描述（专注加餐，达成瞬间自动到账）
  ///
  /// In zh, this message translates to:
  /// **'今日累计专注满 15 分钟，额外获得 10 阳光'**
  String get guard_voucher_desc_focus_meal;

  /// B13.20：buff 券增益描述（专注放大，不占每日专注上限）
  ///
  /// In zh, this message translates to:
  /// **'今日每场专注结算的阳光额外加 20%'**
  String get guard_voucher_desc_focus_boost;

  /// 守卫战 v2（B13）：怪物图鉴卡未解锁态（还没在战斗里遇到过 ⇒ 剪影 + 本文案，名字不显示）
  ///
  /// In zh, this message translates to:
  /// **'还没遇到过'**
  String get guard_intro_locked;

  /// 守卫战 v2（B13.3 玄参：「要说清楚」——在哪、偷什么、后果）
  ///
  /// In zh, this message translates to:
  /// **'凑到阳光边上把阳光偷走，不会碰菜——跑得慢，先拿它练手。'**
  String get guard_intro_desc_sunrat;

  /// 守卫战 v2（B13.3 玄参原话口径：「趴在植物上会偷吃植物的成长进度」）
  ///
  /// In zh, this message translates to:
  /// **'趴在植物上，会偷偷吃掉植物的成长进度，让菜长得变慢。'**
  String get guard_intro_desc_leafbug;

  /// 守卫战 v2（B13.3 玄参：「依此类推，要说清楚」）
  ///
  /// In zh, this message translates to:
  /// **'阳光和植物的成长进度它都偷，最贪心——看到它要优先赶走！'**
  String get guard_intro_desc_sneakthief;

  /// 付费确认卡标题（cost = kGuardPayCost，不写字面量 5 以免与常量脱钩；B13 玄参指定「要花费 {cost} 阳光，进行花园守卫吗？」；B13.2 玄参指定分上下两段（\n），不要让尾字单独占一行）
  ///
  /// In zh, this message translates to:
  /// **'要花费 {cost} 阳光，\n进行花园守卫吗？'**
  String guard_confirm_pay_title(int cost);

  /// 付费确认卡：拒绝按钮（不扣钱、状态不变）
  ///
  /// In zh, this message translates to:
  /// **'今天不赶了'**
  String get guard_confirm_pay_later;

  /// 能量路径确认卡标题（B13.7 玄参：有能量也要二次确认防误操作；不花钱所以不提阳光）
  ///
  /// In zh, this message translates to:
  /// **'要派出向日葵战士，\n进行花园守卫吗？'**
  String get guard_confirm_free_title;

  /// 券卡迷你角标短文案（B13.7 玄参：下面的文字缩减为「浇水 -1 阳光」，阳光用 UI 图标代替，数字由常量派生）
  ///
  /// In zh, this message translates to:
  /// **'浇水'**
  String get guard_voucher_short_water;

  /// No description provided for @guard_voucher_short_labor.
  ///
  /// In zh, this message translates to:
  /// **'除草'**
  String get guard_voucher_short_labor;

  /// No description provided for @guard_voucher_short_fertilize.
  ///
  /// In zh, this message translates to:
  /// **'施肥'**
  String get guard_voucher_short_fertilize;

  /// No description provided for @guard_voucher_short_free_water.
  ///
  /// In zh, this message translates to:
  /// **'免费浇水'**
  String get guard_voucher_short_free_water;

  /// No description provided for @guard_voucher_short_free_fertilize.
  ///
  /// In zh, this message translates to:
  /// **'免费施肥'**
  String get guard_voucher_short_free_fertilize;

  /// B13.19：券卡迷你角标短标题（3 次版）；🔴 不用「×」号（V3-5 文案口径禁 ×）
  ///
  /// In zh, this message translates to:
  /// **'免费浇水3次'**
  String get guard_voucher_short_free_water_3;

  /// B13.19：券卡迷你角标短标题（×2 版）
  ///
  /// In zh, this message translates to:
  /// **'免费施肥2次'**
  String get guard_voucher_short_free_fertilize_2;

  /// B13.20：专注加餐 / 专注放大券的短动作词（横排文字「今日专注 +10 / +20%」）
  ///
  /// In zh, this message translates to:
  /// **'专注'**
  String get guard_voucher_short_focus;

  /// 守卫战 v2（B13.9）：券卡横排文字前缀 —— 「今日{action}」action 为「浇水 −1」等短文案，尾部再拼阳光 UI 小图（en 用 "Today: {action}" 保语序）
  ///
  /// In zh, this message translates to:
  /// **'今日{action}'**
  String guard_chip_inline_prefix(String action);

  /// 结算/过期提示：昨晚被偷走了多少成长。本批未上屏，第四批阳光记录页用
  ///
  /// In zh, this message translates to:
  /// **'昨晚被偷走了 {n} 点成长'**
  String guard_stolen_today(int n);

  /// 结算卡完整版引导行（B13.16 2026-11-12 玄参：打赢的文案里加入完整版还会有高级宝箱掉落，奖励会更丰富这类的提示语）。仅 free 档 + 打赢（未被偷）时渲染
  ///
  /// In zh, this message translates to:
  /// **'开通完整版后，守卫胜利还会掉落高级宝箱，奖励更丰富哦！'**
  String get guard_result_premium_hint;

  /// 结算卡：收下按钮（🔴 claim() 在这里触发，不在战斗开始时 —— 观看/跳过不改变奖励，但发放必须落在「领取」动作上且只落一次）
  ///
  /// In zh, this message translates to:
  /// **'收下'**
  String get guard_result_collect;

  /// No description provided for @wishTreeTitle.
  ///
  /// In zh, this message translates to:
  /// **'我的许愿树'**
  String get wishTreeTitle;

  /// No description provided for @wishPageTitle.
  ///
  /// In zh, this message translates to:
  /// **'美好愿望'**
  String get wishPageTitle;

  /// No description provided for @wishSceneBoxLabel.
  ///
  /// In zh, this message translates to:
  /// **'收藏箱'**
  String get wishSceneBoxLabel;

  /// No description provided for @wishScenePoolLabel.
  ///
  /// In zh, this message translates to:
  /// **'愿望池'**
  String get wishScenePoolLabel;

  /// 收藏箱弹窗顶部说明（玄参 2026-11-30 第四轮 B1，玄参原话）
  ///
  /// In zh, this message translates to:
  /// **'暂时没能实现的愿望可以先放在收藏箱里，以后再拿出来实现'**
  String get wishBoxListHint;

  /// 愿望池弹窗顶部说明（玄参 2026-11-30 第四轮 B1）
  ///
  /// In zh, this message translates to:
  /// **'这里放着已经实现的愿望，点开看看它们是怎么做到的'**
  String get wishPoolListHint;

  /// No description provided for @wishHelpRule1.
  ///
  /// In zh, this message translates to:
  /// **'点「开始许愿」写下愿望，它会变成一颗蛋挂在树上'**
  String get wishHelpRule1;

  /// No description provided for @wishHelpRule2.
  ///
  /// In zh, this message translates to:
  /// **'给愿望想办法、坚持打卡，蛋就会慢慢长大'**
  String get wishHelpRule2;

  /// 玩法说明第 3 条（玄参 2026-11-30 第四轮 B2 要求必须注明）
  ///
  /// In zh, this message translates to:
  /// **'随着专注等级提升，会解锁更多愿望栏'**
  String get wishHelpRule3;

  /// No description provided for @wishHelpRule4.
  ///
  /// In zh, this message translates to:
  /// **'实现的愿望会搬进愿望池，暂时不做的先收进收藏箱'**
  String get wishHelpRule4;

  /// 花园右上角许愿树入口的短标签（玄参 v0.3 真机反馈 1：96dp 内完整显示；与页面标题 wishTreeTitle 分离）
  ///
  /// In zh, this message translates to:
  /// **'许愿树'**
  String get gardenWishTreeEntryLabel;

  /// No description provided for @wishTreeHanging.
  ///
  /// In zh, this message translates to:
  /// **'已挂 {mounted} / 额度 {quota}'**
  String wishTreeHanging(int mounted, int quota);

  /// No description provided for @wishTreeLevel.
  ///
  /// In zh, this message translates to:
  /// **'Lv.{level}'**
  String wishTreeLevel(int level);

  /// No description provided for @wishTreeStart.
  ///
  /// In zh, this message translates to:
  /// **'开始许愿'**
  String get wishTreeStart;

  /// No description provided for @wishTreeSoftGateHint.
  ///
  /// In zh, this message translates to:
  /// **'先在花园里种下一株植物，就能开始许愿啦'**
  String get wishTreeSoftGateHint;

  /// No description provided for @wishTreeSlotFullHint.
  ///
  /// In zh, this message translates to:
  /// **'树上已经挂满啦，继续专注升级就能挂更多'**
  String get wishTreeSlotFullHint;

  /// No description provided for @wishTreeGuideTitle.
  ///
  /// In zh, this message translates to:
  /// **'许愿树小贴士'**
  String get wishTreeGuideTitle;

  /// No description provided for @wishTreeGuideOk.
  ///
  /// In zh, this message translates to:
  /// **'知道啦'**
  String get wishTreeGuideOk;

  /// No description provided for @wishTreeTabTree.
  ///
  /// In zh, this message translates to:
  /// **'树上'**
  String get wishTreeTabTree;

  /// No description provided for @wishTreeTabBox.
  ///
  /// In zh, this message translates to:
  /// **'收藏箱 {count}'**
  String wishTreeTabBox(int count);

  /// No description provided for @wishTreeTabPool.
  ///
  /// In zh, this message translates to:
  /// **'达成所愿池 {count}'**
  String wishTreeTabPool(int count);

  /// No description provided for @wishTreeEmptyTree.
  ///
  /// In zh, this message translates to:
  /// **'树上还没有愿望，点「开始许愿」写下第一个吧'**
  String get wishTreeEmptyTree;

  /// No description provided for @wishTreeEmptyBox.
  ///
  /// In zh, this message translates to:
  /// **'愿望收藏箱还是空的'**
  String get wishTreeEmptyBox;

  /// No description provided for @wishTreeEmptyPool.
  ///
  /// In zh, this message translates to:
  /// **'还没有达成的愿望，继续加油哦'**
  String get wishTreeEmptyPool;

  /// No description provided for @wishTreeWishDate.
  ///
  /// In zh, this message translates to:
  /// **'许愿日期 {date}'**
  String wishTreeWishDate(String date);

  /// No description provided for @wishTreeFulfillDate.
  ///
  /// In zh, this message translates to:
  /// **'实现日期 {date}'**
  String wishTreeFulfillDate(String date);

  /// No description provided for @wishTreePoolDateRange.
  ///
  /// In zh, this message translates to:
  /// **'{wishDate} 许的愿望 · {fulfilledDate} 实现'**
  String wishTreePoolDateRange(String wishDate, String fulfilledDate);

  /// No description provided for @wishTreeWaitDays.
  ///
  /// In zh, this message translates to:
  /// **'等了 {days} 天'**
  String wishTreeWaitDays(int days);

  /// No description provided for @wishTreeTaskBadge.
  ///
  /// In zh, this message translates to:
  /// **'小办法 {count} 个'**
  String wishTreeTaskBadge(int count);

  /// No description provided for @wishWayLabel.
  ///
  /// In zh, this message translates to:
  /// **'小办法'**
  String get wishWayLabel;

  /// No description provided for @wishWayTitle.
  ///
  /// In zh, this message translates to:
  /// **'你的愿望可以通过这些小办法实现哦'**
  String get wishWayTitle;

  /// No description provided for @wishGoGrowthHint.
  ///
  /// In zh, this message translates to:
  /// **'去成长里面实现你的愿望吧'**
  String get wishGoGrowthHint;

  /// No description provided for @wishWayCountBadge.
  ///
  /// In zh, this message translates to:
  /// **'小办法 {count} 个'**
  String wishWayCountBadge(int count);

  /// No description provided for @wishStateHangingHint.
  ///
  /// In zh, this message translates to:
  /// **'想让爸爸妈妈帮帮忙？让他们看看你的愿望吧'**
  String get wishStateHangingHint;

  /// No description provided for @wishStateParentWorking.
  ///
  /// In zh, this message translates to:
  /// **'爸爸妈妈正在帮你想办法实现愿望……'**
  String get wishStateParentWorking;

  /// No description provided for @wishTreeStaleHint.
  ///
  /// In zh, this message translates to:
  /// **'有点久了'**
  String get wishTreeStaleHint;

  /// No description provided for @wishTreeReplyEmpty.
  ///
  /// In zh, this message translates to:
  /// **'爸爸妈妈还没回信'**
  String get wishTreeReplyEmpty;

  /// No description provided for @wishTreeTagRibbon.
  ///
  /// In zh, this message translates to:
  /// **'暂时做不到'**
  String get wishTreeTagRibbon;

  /// No description provided for @wishTreeChangeWish.
  ///
  /// In zh, this message translates to:
  /// **'换一个愿望'**
  String get wishTreeChangeWish;

  /// No description provided for @wishDetailChangeWishShort.
  ///
  /// In zh, this message translates to:
  /// **'换个愿望'**
  String get wishDetailChangeWishShort;

  /// No description provided for @wishDetailCollectShort.
  ///
  /// In zh, this message translates to:
  /// **'放进收藏箱'**
  String get wishDetailCollectShort;

  /// No description provided for @wishDetailPutInPool.
  ///
  /// In zh, this message translates to:
  /// **'放进愿望池'**
  String get wishDetailPutInPool;

  /// No description provided for @wishTreeSelfFulfillConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定是你自己做到的吗？'**
  String get wishTreeSelfFulfillConfirm;

  /// No description provided for @wishTreeBoxFullHint.
  ///
  /// In zh, this message translates to:
  /// **'树上已经挂满啦，先实现一个再取回'**
  String get wishTreeBoxFullHint;

  /// No description provided for @wishTreeMilestone.
  ///
  /// In zh, this message translates to:
  /// **'已盖 {count} 枚章'**
  String wishTreeMilestone(int count);

  /// No description provided for @wishTaskBadgeLabel.
  ///
  /// In zh, this message translates to:
  /// **'愿望任务'**
  String get wishTaskBadgeLabel;

  /// No description provided for @wishTaskBadgeOfWish.
  ///
  /// In zh, this message translates to:
  /// **'愿望任务 · {wishTitle}'**
  String wishTaskBadgeOfWish(String wishTitle);

  /// No description provided for @wishProgressFocusMinutes.
  ///
  /// In zh, this message translates to:
  /// **'已专注 {doneMinutes} 分钟，还差 {leftMinutes} 分钟'**
  String wishProgressFocusMinutes(int doneMinutes, int leftMinutes);

  /// No description provided for @wishProgressTaskCount.
  ///
  /// In zh, this message translates to:
  /// **'已完成 {doneCount} 个小办法，还差 {leftCount} 个'**
  String wishProgressTaskCount(int doneCount, int leftCount);

  /// No description provided for @wishFruitGrowing.
  ///
  /// In zh, this message translates to:
  /// **'愿望的果实正在成长'**
  String get wishFruitGrowing;

  /// No description provided for @wishFruitWaiting.
  ///
  /// In zh, this message translates to:
  /// **'等待开始'**
  String get wishFruitWaiting;

  /// No description provided for @wishNoTargetYet.
  ///
  /// In zh, this message translates to:
  /// **'等爸爸妈妈设定目标'**
  String get wishNoTargetYet;

  /// No description provided for @wishCollectToBox.
  ///
  /// In zh, this message translates to:
  /// **'放进愿望收藏箱'**
  String get wishCollectToBox;

  /// No description provided for @wishRestoreFromBox.
  ///
  /// In zh, this message translates to:
  /// **'取回'**
  String get wishRestoreFromBox;

  /// No description provided for @wishSelfFulfill.
  ///
  /// In zh, this message translates to:
  /// **'我做到了'**
  String get wishSelfFulfill;

  /// No description provided for @wishDetailRealized.
  ///
  /// In zh, this message translates to:
  /// **'实现了'**
  String get wishDetailRealized;

  /// No description provided for @wishRealizedCongrats.
  ///
  /// In zh, this message translates to:
  /// **'恭喜，愿望实现啦！'**
  String get wishRealizedCongrats;

  /// No description provided for @wishSelfFulfillConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定是你自己做到的吗？'**
  String get wishSelfFulfillConfirm;

  /// No description provided for @wishSelfFulfilledBadge.
  ///
  /// In zh, this message translates to:
  /// **'我自己做到的'**
  String get wishSelfFulfilledBadge;

  /// No description provided for @wishParentFulfilledBadge.
  ///
  /// In zh, this message translates to:
  /// **'爸爸妈妈帮我做到的'**
  String get wishParentFulfilledBadge;

  /// No description provided for @wishNoticeReplyTitle.
  ///
  /// In zh, this message translates to:
  /// **'爸爸妈妈回应你啦'**
  String get wishNoticeReplyTitle;

  /// No description provided for @wishNoticeTaskVerified.
  ///
  /// In zh, this message translates to:
  /// **'爸爸妈妈确认你做到啦'**
  String get wishNoticeTaskVerified;

  /// No description provided for @wishNoticeTaskRejected.
  ///
  /// In zh, this message translates to:
  /// **'爸爸妈妈说这个再试试'**
  String get wishNoticeTaskRejected;

  /// No description provided for @wishBoxFullHint.
  ///
  /// In zh, this message translates to:
  /// **'树上已经挂满啦，先实现一个再取回'**
  String get wishBoxFullHint;

  /// No description provided for @wishStaleHint.
  ///
  /// In zh, this message translates to:
  /// **'有点久了'**
  String get wishStaleHint;

  /// No description provided for @wishPlanTogetherHint.
  ///
  /// In zh, this message translates to:
  /// **'和孩子一起商量着填'**
  String get wishPlanTogetherHint;

  /// No description provided for @wishAnnivTitle.
  ///
  /// In zh, this message translates to:
  /// **'历史上的今天'**
  String get wishAnnivTitle;

  /// No description provided for @wishAnnivYearsAgo.
  ///
  /// In zh, this message translates to:
  /// **'这是你{years}年前的今天许的'**
  String wishAnnivYearsAgo(int years);

  /// No description provided for @wishAnnivLastYear.
  ///
  /// In zh, this message translates to:
  /// **'这是你去年今天许的'**
  String get wishAnnivLastYear;

  /// No description provided for @wishAnnivFulfilled.
  ///
  /// In zh, this message translates to:
  /// **'后来它实现了'**
  String get wishAnnivFulfilled;

  /// No description provided for @wishAnnivOnTree.
  ///
  /// In zh, this message translates to:
  /// **'它还在树上等你'**
  String get wishAnnivOnTree;

  /// No description provided for @wishAnnivBoxed.
  ///
  /// In zh, this message translates to:
  /// **'它被收进了愿望收藏箱'**
  String get wishAnnivBoxed;

  /// No description provided for @wishAnnivChanged.
  ///
  /// In zh, this message translates to:
  /// **'你后来换成了别的愿望'**
  String get wishAnnivChanged;

  /// No description provided for @wishAnnivMore.
  ///
  /// In zh, this message translates to:
  /// **'还有 {count} 条'**
  String wishAnnivMore(int count);

  /// No description provided for @wishAnnivLook.
  ///
  /// In zh, this message translates to:
  /// **'看看它'**
  String get wishAnnivLook;

  /// No description provided for @wishAnnivDismiss.
  ///
  /// In zh, this message translates to:
  /// **'收起'**
  String get wishAnnivDismiss;

  /// No description provided for @wishAnnivGone.
  ///
  /// In zh, this message translates to:
  /// **'这个愿望已经不在啦'**
  String get wishAnnivGone;

  /// No description provided for @wishComposeTitle.
  ///
  /// In zh, this message translates to:
  /// **'许个愿吧'**
  String get wishComposeTitle;

  /// No description provided for @wishComposeHint.
  ///
  /// In zh, this message translates to:
  /// **'把你想要的愿望写下来'**
  String get wishComposeHint;

  /// No description provided for @wishComposeCounter.
  ///
  /// In zh, this message translates to:
  /// **'{count}/{max}'**
  String wishComposeCounter(int count, int max);

  /// No description provided for @wishComposeTooLong.
  ///
  /// In zh, this message translates to:
  /// **'字太多啦，删掉一些吧'**
  String get wishComposeTooLong;

  /// No description provided for @wishComposeSubmit.
  ///
  /// In zh, this message translates to:
  /// **'挂到树上'**
  String get wishComposeSubmit;

  /// No description provided for @wishComposeSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'没挂上，草稿帮你留着啦'**
  String get wishComposeSaveFailed;

  /// No description provided for @wishTaskGoFocus.
  ///
  /// In zh, this message translates to:
  /// **'去专注'**
  String get wishTaskGoFocus;

  /// No description provided for @wishTaskDidIt.
  ///
  /// In zh, this message translates to:
  /// **'我做到了'**
  String get wishTaskDidIt;

  /// No description provided for @wishTaskDone.
  ///
  /// In zh, this message translates to:
  /// **'已完成'**
  String get wishTaskDone;

  /// No description provided for @wishTaskPending.
  ///
  /// In zh, this message translates to:
  /// **'等家长确认'**
  String get wishTaskPending;

  /// No description provided for @wishTaskSubmitConfirm.
  ///
  /// In zh, this message translates to:
  /// **'提交后等爸爸妈妈确认，通过后愿望就实现啦'**
  String get wishTaskSubmitConfirm;

  /// No description provided for @parentWishTaskBuyGift.
  ///
  /// In zh, this message translates to:
  /// **'确认后愿望将实现 · 请给小朋友买：{wishText}'**
  String parentWishTaskBuyGift(String wishText);

  /// No description provided for @wishCategoryOther.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get wishCategoryOther;

  /// No description provided for @wishCategoryGift.
  ///
  /// In zh, this message translates to:
  /// **'礼物'**
  String get wishCategoryGift;

  /// No description provided for @wishCategoryExperience.
  ///
  /// In zh, this message translates to:
  /// **'一次体验'**
  String get wishCategoryExperience;

  /// No description provided for @wishCategoryToy.
  ///
  /// In zh, this message translates to:
  /// **'玩具'**
  String get wishCategoryToy;

  /// No description provided for @wishCategoryGrowth.
  ///
  /// In zh, this message translates to:
  /// **'成长'**
  String get wishCategoryGrowth;

  /// No description provided for @wishCategoryCompanionship.
  ///
  /// In zh, this message translates to:
  /// **'陪伴'**
  String get wishCategoryCompanionship;

  /// No description provided for @shared_wish_tag_need_more_time.
  ///
  /// In zh, this message translates to:
  /// **'需要更多时间'**
  String get shared_wish_tag_need_more_time;

  /// No description provided for @shared_wish_tag_over_budget.
  ///
  /// In zh, this message translates to:
  /// **'超出预算'**
  String get shared_wish_tag_over_budget;

  /// No description provided for @shared_wish_tag_not_possible.
  ///
  /// In zh, this message translates to:
  /// **'现实里做不到'**
  String get shared_wish_tag_not_possible;

  /// No description provided for @shared_wish_tag_smaller_wish.
  ///
  /// In zh, this message translates to:
  /// **'换一个更小的愿望'**
  String get shared_wish_tag_smaller_wish;

  /// No description provided for @shared_wish_tag_wait_for_moment.
  ///
  /// In zh, this message translates to:
  /// **'等一个特别的时机'**
  String get shared_wish_tag_wait_for_moment;

  /// No description provided for @shared_wish_tag_parents_working_on_it.
  ///
  /// In zh, this message translates to:
  /// **'爸爸妈妈也在想办法'**
  String get shared_wish_tag_parents_working_on_it;

  /// No description provided for @shared_wish_reply_hard_but_love.
  ///
  /// In zh, this message translates to:
  /// **'这个愿望有点难做到，不过爸爸妈妈记在心里了，我们一起想想别的办法，好吗？'**
  String get shared_wish_reply_hard_but_love;

  /// No description provided for @shared_wish_reply_dinosaur.
  ///
  /// In zh, this message translates to:
  /// **'养恐龙这件事爸爸妈妈真的做不到，但你想要的那种勇敢，我们一定帮你实现。'**
  String get shared_wish_reply_dinosaur;

  /// No description provided for @shared_wish_reply_wait_and_see.
  ///
  /// In zh, this message translates to:
  /// **'现在还不行，我们再等一等，等你再长大一点，也许就可以啦。'**
  String get shared_wish_reply_wait_and_see;

  /// No description provided for @shared_wish_reply_too_expensive.
  ///
  /// In zh, this message translates to:
  /// **'这个要花好多钱，爸爸妈妈想和你商量一个我们都能接受的办法。'**
  String get shared_wish_reply_too_expensive;

  /// No description provided for @shared_wish_reply_smaller_wish.
  ///
  /// In zh, this message translates to:
  /// **'我们可以把它换成一个小一点、但一样开心的愿望，你愿意吗？'**
  String get shared_wish_reply_smaller_wish;

  /// No description provided for @shared_wish_reply_we_saw_it.
  ///
  /// In zh, this message translates to:
  /// **'你的愿望爸爸妈妈看到了，写下来就已经很棒了。'**
  String get shared_wish_reply_we_saw_it;

  /// No description provided for @shared_wish_reply_on_occasion.
  ///
  /// In zh, this message translates to:
  /// **'等 {occasion} 那天，爸爸妈妈会认真准备这个礼物。'**
  String shared_wish_reply_on_occasion(String occasion);

  /// No description provided for @shared_wish_reply_we_want_it_too.
  ///
  /// In zh, this message translates to:
  /// **'爸爸妈妈也想做到，我们一起努力攒一攒，好不好？'**
  String get shared_wish_reply_we_want_it_too;

  /// No description provided for @shared_wish_occasion_birthday.
  ///
  /// In zh, this message translates to:
  /// **'生日'**
  String get shared_wish_occasion_birthday;

  /// No description provided for @shared_wish_occasion_new_year.
  ///
  /// In zh, this message translates to:
  /// **'新年'**
  String get shared_wish_occasion_new_year;

  /// No description provided for @shared_wish_occasion_christmas.
  ///
  /// In zh, this message translates to:
  /// **'圣诞节'**
  String get shared_wish_occasion_christmas;

  /// No description provided for @shared_wish_occasion_end_of_term.
  ///
  /// In zh, this message translates to:
  /// **'期末'**
  String get shared_wish_occasion_end_of_term;

  /// No description provided for @shared_wish_occasion_trip_day.
  ///
  /// In zh, this message translates to:
  /// **'旅行出发日'**
  String get shared_wish_occasion_trip_day;

  /// No description provided for @parent_wish_tree_title.
  ///
  /// In zh, this message translates to:
  /// **'孩子的许愿树'**
  String get parent_wish_tree_title;

  /// No description provided for @parent_wish_section_verify.
  ///
  /// In zh, this message translates to:
  /// **'待我核销'**
  String get parent_wish_section_verify;

  /// No description provided for @parent_wish_section_setup.
  ///
  /// In zh, this message translates to:
  /// **'待我安排'**
  String get parent_wish_section_setup;

  /// No description provided for @parent_wish_section_progress.
  ///
  /// In zh, this message translates to:
  /// **'进行中'**
  String get parent_wish_section_progress;

  /// No description provided for @parent_wish_view_all.
  ///
  /// In zh, this message translates to:
  /// **'查看全部 {count} 条'**
  String parent_wish_view_all(int count);

  /// No description provided for @parent_wish_self_fulfilled_title.
  ///
  /// In zh, this message translates to:
  /// **'✨ 孩子说做到了'**
  String get parent_wish_self_fulfilled_title;

  /// No description provided for @parent_wish_action_setup.
  ///
  /// In zh, this message translates to:
  /// **'设定目标 + 布置任务'**
  String get parent_wish_action_setup;

  /// No description provided for @parent_wish_action_fulfill.
  ///
  /// In zh, this message translates to:
  /// **'直接实现'**
  String get parent_wish_action_fulfill;

  /// No description provided for @parent_wish_action_tag.
  ///
  /// In zh, this message translates to:
  /// **'贴标签 + 温柔回复'**
  String get parent_wish_action_tag;

  /// No description provided for @parent_wish_undo.
  ///
  /// In zh, this message translates to:
  /// **'退回树上'**
  String get parent_wish_undo;

  /// No description provided for @parent_wish_undo_confirm.
  ///
  /// In zh, this message translates to:
  /// **'确定要把这个愿望退回树上吗？'**
  String get parent_wish_undo_confirm;

  /// No description provided for @parent_wish_fulfill_confirm.
  ///
  /// In zh, this message translates to:
  /// **'确定现在就实现这个愿望吗？'**
  String get parent_wish_fulfill_confirm;

  /// No description provided for @parent_wish_empty.
  ///
  /// In zh, this message translates to:
  /// **'暂时没有需要处理的愿望'**
  String get parent_wish_empty;

  /// No description provided for @parent_wish_editor_title.
  ///
  /// In zh, this message translates to:
  /// **'设定目标 + 布置任务'**
  String get parent_wish_editor_title;

  /// No description provided for @parent_wish_tab_goal.
  ///
  /// In zh, this message translates to:
  /// **'目标'**
  String get parent_wish_tab_goal;

  /// No description provided for @parent_wish_tab_tasks.
  ///
  /// In zh, this message translates to:
  /// **'任务'**
  String get parent_wish_tab_tasks;

  /// No description provided for @parent_wish_goal_mode_label.
  ///
  /// In zh, this message translates to:
  /// **'目标口径'**
  String get parent_wish_goal_mode_label;

  /// No description provided for @wishGoalFocusMinutes.
  ///
  /// In zh, this message translates to:
  /// **'专注分钟'**
  String get wishGoalFocusMinutes;

  /// No description provided for @wishGoalTaskCount.
  ///
  /// In zh, this message translates to:
  /// **'任务条数'**
  String get wishGoalTaskCount;

  /// No description provided for @parent_wish_goal_value_label.
  ///
  /// In zh, this message translates to:
  /// **'目标值'**
  String get parent_wish_goal_value_label;

  /// No description provided for @parent_wish_goal_decrease_confirm.
  ///
  /// In zh, this message translates to:
  /// **'调低目标会按已完成进度保底，确定调整吗？'**
  String get parent_wish_goal_decrease_confirm;

  /// No description provided for @parent_wish_goal_increase_confirm.
  ///
  /// In zh, this message translates to:
  /// **'目标一次不能调太高，确定调整吗？'**
  String get parent_wish_goal_increase_confirm;

  /// No description provided for @parent_wish_goal_upscale_reject.
  ///
  /// In zh, this message translates to:
  /// **'请分几次调整'**
  String get parent_wish_goal_upscale_reject;

  /// No description provided for @parent_wish_task_add.
  ///
  /// In zh, this message translates to:
  /// **'添加任务'**
  String get parent_wish_task_add;

  /// No description provided for @parent_wish_task_max.
  ///
  /// In zh, this message translates to:
  /// **'最多 {max} 个任务'**
  String parent_wish_task_max(int max);

  /// No description provided for @parent_wish_task_name.
  ///
  /// In zh, this message translates to:
  /// **'任务名称'**
  String get parent_wish_task_name;

  /// No description provided for @parent_wish_task_focus.
  ///
  /// In zh, this message translates to:
  /// **'专注型任务'**
  String get parent_wish_task_focus;

  /// No description provided for @parent_wish_task_minutes.
  ///
  /// In zh, this message translates to:
  /// **'单次专注（分钟）'**
  String get parent_wish_task_minutes;

  /// No description provided for @parent_wish_task_remove_confirm.
  ///
  /// In zh, this message translates to:
  /// **'删除任务会影响任务条数口径，确定删除吗？'**
  String get parent_wish_task_remove_confirm;

  /// No description provided for @parent_wish_focus_desc.
  ///
  /// In zh, this message translates to:
  /// **'孩子专注达标后自动完成'**
  String get parent_wish_focus_desc;

  /// No description provided for @parent_wish_manual_desc.
  ///
  /// In zh, this message translates to:
  /// **'孩子点「我做到了」，等家长核销'**
  String get parent_wish_manual_desc;

  /// No description provided for @parent_wish_sheet_title.
  ///
  /// In zh, this message translates to:
  /// **'温柔回复'**
  String get parent_wish_sheet_title;

  /// No description provided for @parent_wish_tag_hint.
  ///
  /// In zh, this message translates to:
  /// **'选一个标签（可以跳过）'**
  String get parent_wish_tag_hint;

  /// No description provided for @parent_wish_reply_preset.
  ///
  /// In zh, this message translates to:
  /// **'预设回复'**
  String get parent_wish_reply_preset;

  /// No description provided for @parent_wish_reply_input.
  ///
  /// In zh, this message translates to:
  /// **'想对孩子说的话'**
  String get parent_wish_reply_input;

  /// No description provided for @parent_wish_occasion_hint.
  ///
  /// In zh, this message translates to:
  /// **'选一个时机'**
  String get parent_wish_occasion_hint;

  /// No description provided for @parent_wish_tag_apply.
  ///
  /// In zh, this message translates to:
  /// **'贴上标签'**
  String get parent_wish_tag_apply;

  /// No description provided for @parent_wish_reply_apply.
  ///
  /// In zh, this message translates to:
  /// **'发送回复'**
  String get parent_wish_reply_apply;

  /// No description provided for @parent_wish_verify.
  ///
  /// In zh, this message translates to:
  /// **'核销'**
  String get parent_wish_verify;

  /// No description provided for @parent_wish_reject.
  ///
  /// In zh, this message translates to:
  /// **'驳回'**
  String get parent_wish_reject;

  /// No description provided for @premium_revoked_dialog_title.
  ///
  /// In zh, this message translates to:
  /// **'权益已撤销'**
  String get premium_revoked_dialog_title;

  /// No description provided for @premium_revoked_dialog_body.
  ///
  /// In zh, this message translates to:
  /// **'该订单已全额退款，对应激活码已被吊销。为保护付费内容，本地权益票据将被清除，App 会回到免费档。如有疑问请查看购买页的退款说明。'**
  String get premium_revoked_dialog_body;

  /// No description provided for @premium_revoked_dialog_confirm.
  ///
  /// In zh, this message translates to:
  /// **'我知道了'**
  String get premium_revoked_dialog_confirm;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
