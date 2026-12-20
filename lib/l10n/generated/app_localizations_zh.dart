// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get app_title => '小小葵番茄钟';

  @override
  String get consent_welcome_title => '欢迎使用小小葵番茄钟';

  @override
  String get consent_compliance_body =>
      '· 我们只收集专注时长、打卡等必要数据；\n· 全部数据加密存储在本机，不上传云端；\n· 无账号、无广告、无社交，不采集通讯录与位置。';

  @override
  String get consent_btn_agree => '同意并开始';

  @override
  String get consent_btn_back_garden => '返回花园';

  @override
  String consent_update_notice(String version) {
    return '隐私政策已更新（$version），请重新阅读并确认。';
  }

  @override
  String get consent_btn_disagree => '不同意';

  @override
  String get consent_view_policy => '查看完整隐私政策 ›';

  @override
  String get consent_decline_title => '为什么需要同意？';

  @override
  String get consent_decline_body =>
      '小小葵番茄钟的所有数据都只保存在这台设备上，不会上传到任何服务器，我们需要您同意这份说明才能开始使用。\n\n您可以再看看说明或隐私政策，也可以选择退出应用。';

  @override
  String get consent_decline_stay => '再想想';

  @override
  String get consent_decline_exit => '退出应用';

  @override
  String get consent_data_title => '这个应用里有哪些数据';

  @override
  String get consent_data_focus => '专注计时与任务打卡记录';

  @override
  String get consent_data_garden => '花园植物与孩子资料（昵称、头像）';

  @override
  String get consent_data_local => '全部加密存储在本机，卸载后本机数据删除；家长 PIN 存于系统安全区，重装后仍保留';

  @override
  String get consent_data_none => '无账号、无广告、无追踪，不联网上传';

  @override
  String get privacy_policy_title => '隐私政策';

  @override
  String get privacy_policy_load_failed => '政策内容加载失败，请重试。';

  @override
  String get parent_settings_entry_privacy_sub => '应用内随时查看完整隐私政策';

  @override
  String get shared_lang_title => '语言';

  @override
  String get shared_lang_follow_system => '跟随系统';

  @override
  String get shared_ok => '确定';

  @override
  String get shared_unlimited => '不限';

  @override
  String get parent_settings_lang_entry => '语言';

  @override
  String get premium_gate_feature_one_click_care => '花园一键操作';

  @override
  String get premium_gate_feature_pot_capacity => '更多花盆';

  @override
  String get premium_gate_feature_parent_report => '家长专注报告';

  @override
  String get premium_gate_feature_task_templates => '更多成长项模板';

  @override
  String get premium_gate_feature_reward_templates => '更多奖励模板';

  @override
  String get premium_gate_feature_multi_child => '多孩子档案';

  @override
  String get premium_gate_feature_deep_report => '深度专注报告';

  @override
  String get premium_gate_feature_export_share => '数据导出与分享';

  @override
  String get premium_gate_feature_memoir_export => '纪念册导出';

  @override
  String get premium_gate_feature_family_sharing => '家庭共享';

  @override
  String get premium_gate_feature_title_perks => '称号专属属性';

  @override
  String get premium_gate_feature_guard_ultimate => '守卫大招';

  @override
  String get guard_ultimate_empty_hint => '能量不足，专注可以攒能量哦';

  @override
  String get guard_ultimate_empty_hint_light => '请专注去获得能量吧';

  @override
  String get guard_ultimate_locked_hint => '需要解锁完整版才能释放专属技能';

  @override
  String get guard_ultimate_help_title => '向日葵技能怎么用';

  @override
  String guard_ultimate_help_body(String minutes, String cells) {
    return '专注 $minutes 分钟攒 1 格能量，最多 $cells 格。守卫战斗中点向日葵战士释放大招，无视闪避、清空当前所有怪物！';
  }

  @override
  String get guard_ultimate_help_confirm => '知道了';

  @override
  String get guard_ultimate_help_premium_hint => '完整版可解锁向日葵战士技能';

  @override
  String get guard_ultimate_lock_semantics => '买断后可用';

  @override
  String guard_ultimate_energy_semantics(String cell, String percent) {
    return '大招能量 $cell：$percent%';
  }

  @override
  String premium_gate_upsell_title(String name) {
    return '解锁「$name」';
  }

  @override
  String get premium_gate_upsell_subtitle => '一次买断，永久解锁全部功能';

  @override
  String get premium_gate_upsell_btn => '查看详情';

  @override
  String get premium_gate_upsell_dialog_title => '升级解锁';

  @override
  String premium_gate_upsell_dialog_message(String name) {
    return '「$name」需要一次性买断解锁。';
  }

  @override
  String get premium_gate_later => '稍后';

  @override
  String get premium_gate_unlock_all => '解锁全部功能';

  @override
  String premium_quota_snack(String limit, int count) {
    return '免费版最多 $limit（当前 $count），删除多余内容后即可新增';
  }

  @override
  String get child_lock_title => '睡觉时间';

  @override
  String get child_lock_sleeping => '🌻 向日葵睡觉中';

  @override
  String child_lock_body(int hour) {
    return '晚上 $hour:00 后向日葵要休息啦，明天再陪你专注~';
  }

  @override
  String get child_rest_title => '休息一下';

  @override
  String child_rest_body(int sec) {
    return '休息一下，喝口水～ 还剩 $sec 秒';
  }

  @override
  String get child_rest_done => '我休息好了';

  @override
  String child_eyecare_countdown(int sec) {
    return '还剩 $sec 秒';
  }

  @override
  String get child_eyecare_title => '眼睛休息一下吧';

  @override
  String get shared_back => '返回';

  @override
  String get shared_start_focus => '开始专注';

  @override
  String get shared_sunlight => '阳光';

  @override
  String get child_today_sunlight_title => '今日获取阳光';

  @override
  String get child_today_focus_label => '今日专注';

  @override
  String child_today_minutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String child_today_focus_count(int count) {
    return '· $count 次';
  }

  @override
  String get child_today_growth_label => '今日成长';

  @override
  String get child_today_all_done => '全部完成 🌻';

  @override
  String get child_today_growth_hint => '想赚成长阳光？从「成长」里点具体项目开始专注 🌻';

  @override
  String child_settle_secs(int sec) {
    return '$sec 秒';
  }

  @override
  String child_settle_mins(int min) {
    return '$min 分钟';
  }

  @override
  String child_settle_min_sec(int min, int sec) {
    return '$min 分 $sec 秒';
  }

  @override
  String get child_settle_task_label => '成长项';

  @override
  String get child_settle_task_skipped => '成长项结算没能完成，不影响本次专注阳光';

  @override
  String child_settle_task_capped(String sun) {
    return '（今日阳光已达上限，本次只到账 $sun ☀）';
  }

  @override
  String child_settle_task_done(String capped, String name, String sun) {
    return '成长项「$name」完成 +$sun ☀$capped';
  }

  @override
  String child_settle_task_progress(String name) {
    return '成长项「$name」还差一点，下次专注够时长就算上啦 🌻';
  }

  @override
  String child_settle_task_partial(int minutes, int percent, String sun) {
    return '提前结束 · 实际 $minutes 分钟 · 完成度 $percent% · 得 $sun 阳光';
  }

  @override
  String get child_settle_title => '专注结束啦';

  @override
  String get child_settle_this_session => '本次专注';

  @override
  String get child_settle_collected => '收集阳光';

  @override
  String get child_settle_eyecare_reward => '护眼奖励';

  @override
  String get child_settle_task_reward => '任务奖励';

  @override
  String get child_settle_voucher_bonus => '券加成';

  @override
  String get child_settle_today_total => '今日累计';

  @override
  String get child_settle_balance => '拥有阳光';

  @override
  String get child_settle_too_short => '这次太短啦，向日葵没来得及收集阳光（≥5 分钟才有产出哦）';

  @override
  String get child_settle_cap_title => '🌻 今天专注额度用完啦';

  @override
  String child_settle_cap_body_detail(String cheer, String detail) {
    return '超出额度的部分就不再收集阳光了$detail。$cheer';
  }

  @override
  String child_settle_cap_orig_vs_net(String net, String raw) {
    return '（原本 $raw ☀️，实到 $net ☀️）';
  }

  @override
  String get child_settle_cap_cheer => '今天已经很棒啦，明天再来吧！';

  @override
  String get child_settle_home => '回首页';

  @override
  String get child_feedback_collected => '太好了，又收集到阳光了。';

  @override
  String get child_feedback_welcome_back => '欢迎回来';

  @override
  String get child_feedback_rest_hint => '休息一下就回来哦';

  @override
  String get child_feedback_miss => '向日葵想你了，回来看看吧';

  @override
  String get child_avatar_pick => '选择头像';

  @override
  String get child_avatar_hint => '种下过的植物可以拿来当头像';

  @override
  String get child_cap_single_title => '休息一下，等会再来玩';

  @override
  String get child_cap_daily_title => '先歇一会儿吧';

  @override
  String child_cap_single_body(int minutes) {
    return '已经连续玩 $minutes 分钟啦，让眼睛休息一下';
  }

  @override
  String get child_cap_daily_body => '今天逛 App 的时间用完啦';

  @override
  String get child_cap_chip_rest => '休息一会';

  @override
  String get child_cap_chip_daily => '今日上限';

  @override
  String child_cap_unlock_in(int minutes) {
    return '$minutes 分钟后解锁';
  }

  @override
  String child_cap_minutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String get child_cap_chip_go_today => '去「今日」';

  @override
  String get child_cap_chip_earn => '专注赚阳光';

  @override
  String get child_cap_btn_go_focus => '去「今日」开始专注 🌻';

  @override
  String get child_cap_ok => '知道啦';

  @override
  String get child_entry_pick_duration => '这次想专注多久？';

  @override
  String child_entry_cap_daily(int cap) {
    return '今天的专注时间已经用完啦（每日上限 $cap 分钟），明天再来';
  }

  @override
  String child_entry_remaining_today(int cap, int minutes) {
    return '今天还可以专注 $minutes 分钟（每日上限 $cap 分钟）';
  }

  @override
  String get child_entry_free => '自由';

  @override
  String get child_entry_custom => '自定义';

  @override
  String get child_entry_custom_title => '自定义时长（分钟）';

  @override
  String get child_entry_quota_empty => '今日额度已用完';

  @override
  String child_entry_custom_hint_max(int max) {
    return '可选 $max 分钟以内';
  }

  @override
  String child_entry_custom_hint_capped(int max) {
    return '可选 $max 分钟以内（受今日剩余额度限制）';
  }

  @override
  String get child_entry_options_title => '专注时的小设置';

  @override
  String get child_entry_dnd => '屏蔽通知（勿扰）';

  @override
  String get child_entry_dnd_hint => '专注时屏蔽短信/来电等打扰';

  @override
  String get child_entry_sound => '提示音效';

  @override
  String get child_entry_sound_hint => '专注收集阳光时的提示音';

  @override
  String get child_entry_bgm => '背景音乐';

  @override
  String get child_entry_bgm_hint => '专注时循环轻柔背景乐';

  @override
  String child_entry_minutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String child_entry_cap_snack(int cap) {
    return '今日专注已达上限（$cap 分钟），明天再来哦';
  }

  @override
  String child_entry_cap_snack2(int cap) {
    return '今天的专注时间用完啦（上限 $cap 分钟），明天再来哦';
  }

  @override
  String child_entry_remaining_snack(int minutes, int remaining) {
    return '今天只剩 $remaining 分钟额度了，这次就专注 $minutes 分钟吧';
  }

  @override
  String get child_focus_dnd_permission => '请在系统设置中开启勿扰权限以屏蔽通知';

  @override
  String get child_focus_exit_title => '确定结束吗？';

  @override
  String get child_focus_exit_body => '向日葵还在这儿陪着你，要现在结束专注吗？';

  @override
  String get child_focus_exit_stay => '再坐一会';

  @override
  String get child_focus_exit_end => '结束';

  @override
  String get child_focus_debug_ff => '调试：快进 5 分钟（护眼触发用）';

  @override
  String get child_focus_free_label => '自由专注';

  @override
  String get child_focus_session_label => '本次专注';

  @override
  String get child_focus_dnd_off => '未开启勿扰，通知仍会打扰';

  @override
  String get child_focus_dnd_go => '去开启';

  @override
  String get child_focus_wait_back => '向日葵在等你回来';

  @override
  String get child_focus_paused => '已暂停';

  @override
  String get child_focus_buffer_eyecare => '🌻 让眼睛休息一下吧';

  @override
  String get child_focus_buffer_end => '🌻 专注结束啦';

  @override
  String get child_focus_buffer_resume_hint => '休息完继续加油哦';

  @override
  String get child_focus_buffer_eyecare2 => '让眼睛休息一下吧';

  @override
  String get child_focus_cap_notice => '今天的专注额度用完啦，剩下的时间不再收集阳光，累了随时可以结束哦';

  @override
  String get child_focus_no_touch => '本屏不可交互 · 竖屏即可结束';

  @override
  String get child_shell_tab_today => '今日';

  @override
  String get child_shell_tab_growth => '成长';

  @override
  String get child_shell_tab_garden => '花园';

  @override
  String get child_shell_tab_store => '商店';

  @override
  String get child_shell_tab_mine => '我的';

  @override
  String get child_shell_verify_title => '🎉 家长已确认你的兑换';

  @override
  String get child_shell_item_reward => '奖励';

  @override
  String child_shell_item_cost(int sun) {
    return '-$sun 阳光';
  }

  @override
  String child_shell_verify_total(int total) {
    return '共扣除 $total 阳光';
  }

  @override
  String get child_shell_reject_title => '🚫 兑换未被通过';

  @override
  String child_shell_reject_subtitle(String note) {
    return '（$note）';
  }

  @override
  String get child_shell_reject_reason => '家长拒绝了该申请';

  @override
  String get child_shell_gift_title => '🎁 爸爸妈妈送来阳光啦';

  @override
  String get child_shell_gift_item_name => '家长赠予';

  @override
  String get child_shell_gift_footer => '阳光已经放进你的花园，快去种点什么吧！';

  @override
  String get child_shell_reject_footer => '本次阳光未被扣除，可重新兑换其他奖励';

  @override
  String get child_shell_task_footer_capped => '今日成长奖励已达上限，本次没有新增阳光';

  @override
  String child_shell_task_footer_partial(int capped, int total) {
    return '共获得 $total 阳光（$capped 项今日额度已满，未发放）';
  }

  @override
  String child_shell_task_footer(int total) {
    return '共获得 $total 阳光';
  }

  @override
  String get child_shell_task_title => '🎉 家长已确认你的成长任务';

  @override
  String get child_shell_task_fallback => '成长任务';

  @override
  String child_shell_task_item_sun(int sun) {
    return '+$sun 阳光';
  }

  @override
  String get child_shell_task_item_capped => '今日额度已满';

  @override
  String garden_settle_withered(Object parts) {
    return '花朵凋谢，奖励已自动收下：$parts';
  }

  @override
  String garden_dew_overflow_settled(Object parts) {
    return '晨露攒满 3 份，新的已自动收下：$parts';
  }

  @override
  String shared_op_failed(Object error) {
    return '操作失败：$error';
  }

  @override
  String garden_shovel_refund(int refund) {
    return '铲除成功，返还 $refund ☀';
  }

  @override
  String get garden_shovel_ok => '铲除成功';

  @override
  String garden_collect_gift_prefix(Object body) {
    return '盛开的礼物：$body';
  }

  @override
  String get garden_cleared_weed => '除草成功';

  @override
  String get garden_cleared_pest => '除虫成功';

  @override
  String garden_reward_sunlight(int count) {
    return '+$count ☀ 阳光';
  }

  @override
  String garden_seed_decomposed(int count, String rarity) {
    return '重复的$rarity种子已分解为 $count 植物碎片';
  }

  @override
  String garden_reward_fragments(int count) {
    return '+$count 植物碎片';
  }

  @override
  String garden_seed_dropped(String rarity) {
    return '掉落$rarity种子';
  }

  @override
  String get garden_gift_default => '收到一份小礼物～';

  @override
  String get garden_fx_sprout => '发芽啦！🌱';

  @override
  String get garden_fx_grow => '长大啦！🌿';

  @override
  String get garden_fx_bloom => '开花啦！🌻';

  @override
  String garden_need_more_sun(int missing) {
    return '阳光不足，还差 $missing ☀ —— 去专注赚阳光吧';
  }

  @override
  String get garden_expand_title => '要给花园腾一个花盆吗？';

  @override
  String get garden_row_expand_cost => '本次扩容';

  @override
  String get garden_row_balance => '当前阳光';

  @override
  String garden_expand_note(int count, int next) {
    return '花园容量：$count 盆 → $next 盆';
  }

  @override
  String get garden_confirm_deduct => '确定，扣除';

  @override
  String get garden_batch_none_water => '今天没有可浇水的植物';

  @override
  String get garden_batch_none_fertilize => '今天没有可施肥的植物';

  @override
  String get garden_batch_none_care => '没有需要护理的植物';

  @override
  String get garden_batch_none_collect => '暂时没有可以采集的晨露';

  @override
  String get garden_row_total_cost => '本次合计扣除';

  @override
  String garden_water_note(int count, int cost) {
    return '将对 $count 盆植物各浇 1 次水（每盆 $cost ☀）';
  }

  @override
  String garden_water_note_range(int count, int low, int high) {
    return '将对 $count 盆植物各浇 1 次水（每盆 $low~$high ☀）';
  }

  @override
  String garden_fertilize_note(int count, int cost) {
    return '将对 $count 盆植物各施 1 次肥（每盆 $cost ☀）';
  }

  @override
  String garden_fertilize_note_range(int count, int low, int high) {
    return '将对 $count 盆植物各施 1 次肥（每盆 $low~$high ☀）';
  }

  @override
  String get garden_row_cleanup => '本次清理';

  @override
  String garden_cleanup_count(int count) {
    return '$count 处';
  }

  @override
  String garden_care_note(int weed, int pest) {
    return '奖励照常发放：除草 +$weed ☀ / 除虫 +$pest ☀';
  }

  @override
  String garden_care_note_total(int count, int total) {
    return '共清理 $count 处，奖励合计 +$total ☀';
  }

  @override
  String get garden_oneclick_water_title => '要一键浇水吗？';

  @override
  String get garden_oneclick_fertilize_title => '要一键施肥吗？';

  @override
  String get garden_oneclick_care_title => '要一键护理吗？';

  @override
  String garden_oneclick_water_ok(int count) {
    return '一键浇水成功 ×$count';
  }

  @override
  String garden_oneclick_fertilize_ok(int count) {
    return '一键施肥成功 ×$count';
  }

  @override
  String garden_oneclick_care_ok(int count) {
    return '一键护理成功 ×$count';
  }

  @override
  String get garden_guard_buff_water => '今日浇水 −1 ☀';

  @override
  String get garden_guard_buff_labor => '今日除草除虫 +1 ☀';

  @override
  String get garden_guard_buff_fertilize => '今日施肥 −2 ☀';

  @override
  String get garden_guard_buff_free_water => '今日 1 盆浇水免费';

  @override
  String get garden_guard_buff_free_fertilize => '今日 1 盆施肥免费';

  @override
  String get garden_guard_buff_exhausted => '已用完';

  @override
  String get garden_pick_plant_title => '选择要种的植物';

  @override
  String get garden_cost_free => '免费';

  @override
  String get garden_cost_seed => '种子';

  @override
  String garden_cost_sunlight(int count) {
    return '$count 阳光';
  }

  @override
  String get garden_reason_no_sun => '阳光不足';

  @override
  String garden_cost_fragments(int count) {
    return '$count 植物碎片';
  }

  @override
  String garden_reason_no_fragments(int count) {
    return '植物碎片不足（当前 $count 片）';
  }

  @override
  String get garden_row_plant => '本次种植';

  @override
  String garden_row_use_seed(String rarity) {
    return '使用$rarity种子';
  }

  @override
  String garden_seed_count(int count) {
    return '$count 粒';
  }

  @override
  String get garden_row_seed_balance => '当前种子';

  @override
  String garden_seed_remaining(int count) {
    return '种下后剩余 $count 粒';
  }

  @override
  String get garden_row_use_fragments => '使用植物碎片';

  @override
  String garden_fragment_cost(int count) {
    return '−$count 片';
  }

  @override
  String get garden_row_fragment_balance => '当前碎片';

  @override
  String garden_fragment_count(int count) {
    return '$count 片';
  }

  @override
  String garden_fragment_remaining(int count) {
    return '种下后剩余 $count 片';
  }

  @override
  String garden_sun_remaining(int count) {
    return '种下后剩余 $count ☀';
  }

  @override
  String get garden_unknown_plant => '未知植物';

  @override
  String garden_load_failed(Object error) {
    return '加载失败：$error';
  }

  @override
  String get garden_title => '我的花园';

  @override
  String get garden_refresh_tooltip => '刷新成长';

  @override
  String get garden_rarity_common => '普通';

  @override
  String get garden_rarity_premium => '精英';

  @override
  String get garden_flip_back => '点此翻回正面';

  @override
  String get garden_action_water => '一键浇水';

  @override
  String get garden_action_fertilize => '一键施肥';

  @override
  String get garden_action_care => '一键护理';

  @override
  String get garden_action_collect => '一键采集';

  @override
  String get garden_oneclick_title => '一键操作';

  @override
  String get garden_help_sheet_title => '碎片与种子';

  @override
  String get garden_help_fragment_title => '植物碎片';

  @override
  String get garden_help_fragment_use => '种植植物时可以代替阳光支付（精英植物要用碎片兑换）。';

  @override
  String get garden_help_fragment_how => '植物开花时的奖励里随机掉落。';

  @override
  String get garden_help_common_seed_title => '普通植物种子';

  @override
  String get garden_help_common_seed_use => '免费种下一株普通植物，种下时优先使用（不用扣阳光）。';

  @override
  String get garden_help_common_seed_how => '普通植物开花后小概率掉落；重复的种子会自动变成碎片。';

  @override
  String get garden_help_premium_seed_title => '精英植物种子';

  @override
  String get garden_help_premium_seed_use => '免费种下一株精英植物，种下时优先使用（不用扣碎片）。';

  @override
  String get garden_help_premium_seed_how => '精英植物开花后小概率掉落；重复的种子会自动变成碎片。';

  @override
  String garden_help_use_prefix(Object text) {
    return '用途：$text';
  }

  @override
  String garden_help_how_prefix(Object text) {
    return '获得：$text';
  }

  @override
  String get shared_got_it => '知道啦';

  @override
  String shared_load_failed(Object error) {
    return '加载失败：$error';
  }

  @override
  String get shared_retry => '重试';

  @override
  String get shared_refresh => '刷新';

  @override
  String get shared_cancel => '取消';

  @override
  String get shared_no_sunlight => '阳光不足';

  @override
  String get shared_week_quota_full => '本周额度已满';

  @override
  String get shared_redeem => '兑换';

  @override
  String get store_title => '阳光商店';

  @override
  String get store_empty_hint => '商店还没上架奖励，请让家长先添加奖励模板';

  @override
  String get store_confirm_title => '确认兑换？';

  @override
  String get store_row_item => '兑换物品';

  @override
  String get store_row_cost => '消耗阳光';

  @override
  String get store_row_available => '可用阳光';

  @override
  String get store_warning_redeem => '提交后需家长核销，核销通过才会扣除阳光。';

  @override
  String get store_confirm_ok => '确认兑换';

  @override
  String get store_confirm_think => '再想想';

  @override
  String get store_result_verified => '兑换成功！阳光已扣除';

  @override
  String get store_result_cooldown => '本周已领过啦';

  @override
  String get store_result_no_balance => '阳光不足，再去专注赚一些吧';

  @override
  String get store_result_pool_full => '本周额度已满，下周再来吧';

  @override
  String get store_pending_feedback => '已提交，等家长确认哦～';

  @override
  String store_pending_pill(int count) {
    return '待核销 $count';
  }

  @override
  String get store_celebration_text => '兑换成功！\n阳光已扣除';

  @override
  String task_checkin_failed(Object error) {
    return '打卡失败：$error';
  }

  @override
  String get task_feedback_pending => '已经告诉爸爸妈妈啦，等他们确认就发阳光 🌻';

  @override
  String task_feedback_cap(int cap) {
    return '今天的成长奖励已经拿满 $cap 啦，明天再来';
  }

  @override
  String task_feedback_capped(Object granted) {
    return '太棒了！+$granted 阳光（今日成长奖励已达上限，本次只到账 $granted）';
  }

  @override
  String task_feedback_granted(Object granted) {
    return '太棒了！+$granted 阳光';
  }

  @override
  String get task_perfect_title => '🌻 今日成长项全部完成！';

  @override
  String get task_perfect_footer => '你今天把全部成长项都做完啦，获得「完美日」标记！';

  @override
  String get task_perfect_ok => '太棒啦';

  @override
  String get task_empty_hint => '今天没有成长项，去玩吧 🌻';

  @override
  String get task_progress_title => '今日成长';

  @override
  String task_weekly_more(int count) {
    return '· 另有每周 $count 项';
  }

  @override
  String get task_badge_daily => '每日';

  @override
  String get task_badge_weekly => '每周';

  @override
  String task_info_focus(Object subject, int reward) {
    return '$subject · 需专注 · +$reward ☀';
  }

  @override
  String task_info_plain(Object subject, int reward) {
    return '$subject · +$reward ☀';
  }

  @override
  String get task_status_waiting => '等家长确认';

  @override
  String get task_status_done_focus => '已完成';

  @override
  String get task_status_done => '已做到';

  @override
  String child_task_partial_note(int minutes, int percent) {
    return '实际 $minutes 分钟 · 完成度 $percent%';
  }

  @override
  String get task_action_do => '我做';

  @override
  String get task_action_do2 => '到了';

  @override
  String get task_action_focus => '去专注';

  @override
  String task_focus_minutes(int count) {
    return '$count分钟';
  }

  @override
  String get task_focus_confirm_title => '进入专注？';

  @override
  String task_focus_confirm_message(int count) {
    return '将开始 $count 分钟专注，专注期间会静音通知，开始后请尽量不离开。';
  }

  @override
  String get task_checkin_confirm_title => '提交打卡？';

  @override
  String get task_checkin_confirm_message => '确认做完了就提交给爸爸妈妈吧，等他们确认后就能收到阳光啦。';

  @override
  String get task_checkin_confirm_ok => '提交';

  @override
  String profile_balance_line(int count) {
    return '我的阳光：$count';
  }

  @override
  String get profile_source_label => '来源';

  @override
  String get profile_achievements_title => '累计成就';

  @override
  String get profile_stat_focus_minutes => '累计专注时长';

  @override
  String profile_value_minutes(int count) {
    return '$count 分钟';
  }

  @override
  String get profile_stat_sessions => '累计专注次数';

  @override
  String profile_value_times(int count) {
    return '$count 次';
  }

  @override
  String get profile_stat_valid_days => '累计有效专注天数';

  @override
  String profile_value_days(int count) {
    return '$count 天';
  }

  @override
  String get profile_stat_checkins => '累计成长打卡';

  @override
  String get profile_stat_bloomed => '累计开花植物';

  @override
  String profile_value_plants(int count) {
    return '$count 株';
  }

  @override
  String get profile_stat_eyecare => '累计护眼';

  @override
  String get profile_garden_stats_title => '花园统计';

  @override
  String get profile_stat_water => '浇水';

  @override
  String get profile_stat_fertilize => '施肥';

  @override
  String get profile_stat_weed => '除草';

  @override
  String get profile_stat_pest => '除虫';

  @override
  String get profile_stat_guard => '花园守卫';

  @override
  String get hist_title => '阳光来源记录';

  @override
  String get hist_empty_hint => '还没有阳光记录哦 🌻';

  @override
  String get hist_balance_label => '当前拥有阳光';

  @override
  String get hist_other => '其他';

  @override
  String hist_subtitle(Object time, int balance) {
    return '$time · 余额 $balance ☀';
  }

  @override
  String get card_stage_seed => '种子';

  @override
  String get card_stage_sprout => '幼苗';

  @override
  String get card_stage_adult => '成株';

  @override
  String get card_status_growing => '成长中';

  @override
  String get card_status_bloomed => '已开花 🌻';

  @override
  String get card_status_wilting => '枯萎中（快救回！）';

  @override
  String get card_status_dead => '已枯萎';

  @override
  String get card_mood_happy => '😊 今天有专注，我很开心';

  @override
  String get card_mood_calm => '😌 状态平稳';

  @override
  String get card_mood_thirsty => '🥵 有点口渴，该浇水啦';

  @override
  String get card_hint_bloomed => '已开花 🌻 每天养护，明天晨露阳光满额';

  @override
  String get card_hint_next_soon => '即将进入下一阶段…';

  @override
  String card_hint_progress(int percent) {
    return '本阶段成长 $percent%';
  }

  @override
  String card_hint_grow_days(int days) {
    return '每天按时养护，还需约 $days 天长成';
  }

  @override
  String card_hint_bloom_left(Object days) {
    return '花期剩余 $days 天';
  }

  @override
  String get card_action_shovel => '铲除';

  @override
  String get card_action_clear => '铲除回收';

  @override
  String get card_action_water => '浇水';

  @override
  String card_action_water_gain(Object gain) {
    return '浇水 +$gain%';
  }

  @override
  String get card_action_fertilize => '施肥';

  @override
  String card_action_fertilize_gain(Object gain) {
    return '施肥 +$gain%';
  }

  @override
  String card_quota_left(int water, int waterMax, int fert, int fertMax) {
    return '今日剩余：浇水 $water/$waterMax 次 · 施肥 $fert/$fertMax 次';
  }

  @override
  String get card_wilt_easy => '浇水 1 次即可救回';

  @override
  String card_wilt_hard(int water, int fert) {
    return '需浇水 $water 次 + 施肥 $fert 次才能救回';
  }

  @override
  String care_shovel_title(Object name) {
    return '要铲除「$name」吗？';
  }

  @override
  String get care_this_plant => '这株植物';

  @override
  String get care_shovel_warning => '铲除后这株植物会消失。';

  @override
  String get care_row_refund => '返还种植阳光';

  @override
  String get care_note_no_refund_water => '浇水施肥的阳光不返还';

  @override
  String get care_note_no_refund => '本次铲除不返还阳光';

  @override
  String get care_confirm_shovel => '确定铲除';

  @override
  String get care_gone_hint => '这株植物已经不在花园里啦';

  @override
  String get care_footer_hint =>
      '植物也会随时间自然生长，按时养护才能早点开花 🌻\n盛开后每天浇 1 次水或施 1 次肥，第二天晨露阳光才是满额 🌻\n（忘了也会掉落，只是阳光减半 —— 不会一点都没有）';

  @override
  String plant_confirm_title(Object name) {
    return '要种下$name吗？';
  }

  @override
  String get plant_confirm_ok => '确定种植';

  @override
  String pot_tooltip_weed(int count) {
    return '有杂草，点我拔掉 +$count ☀';
  }

  @override
  String pot_tooltip_pest(int count) {
    return '有害虫，点我除掉 +$count ☀';
  }

  @override
  String pot_label_bloomed(Object name) {
    return '$name · 开花';
  }

  @override
  String pot_label_wilting(Object name) {
    return '$name · 快救回';
  }

  @override
  String pot_label_dead(Object name) {
    return '$name · 已枯萎';
  }

  @override
  String get pot_label_locked => '需解锁';

  @override
  String pot_label_expand(int cost) {
    return '加盆 · $cost☀';
  }

  @override
  String pot_label_shortfall(int count) {
    return '还差 $count☀';
  }

  @override
  String get ghelp_title => '玩法说明';

  @override
  String get garden_sign_label => '玩法';

  @override
  String get ghelp_earn_title => '怎么挣阳光';

  @override
  String ghelp_earn_detail(int perMinute, int eyeCare) {
    return '白天专注就能挣阳光：每分钟 +$perMinute ☀；\n完成成长任务打卡，还能获得额外的阳光（按专注时长算）；\n认真做完护眼休息，也有 +$eyeCare ☀。';
  }

  @override
  String get ghelp_use_title => '阳光能干什么';

  @override
  String ghelp_use_detail(
      int sunCost, int fragmentCost, int waterCost, int fertCost) {
    return '在花园种植物（点空花盆选一株）：普通植物花 $sunCost ☀ 或 $fragmentCost 片碎片；\n给植物浇水 $waterCost ☀/次起、施肥 $fertCost ☀/次起；\n不要的植物铲掉，能拿回一半阳光；\n也可以去「商店」兑换喜欢的奖励。';
  }

  @override
  String get ghelp_grow_title => '植物怎么长大';

  @override
  String ghelp_grow_detail(int waterGain, int fertGain, int waterMax,
      int fertMax, int interval, int bloomDays) {
    return '不照顾也会随时间自己长大；浇水 +$waterGain%、施肥 +$fertGain% 长得更快\n（花谢后重新养时增量会小一些，看按钮上的实际数字；\n每天最多浇 $waterMax 次、施 $fertMax 次，两次浇水要隔 $interval 分钟）；\n进度养满就开花，开满 $bloomDays 天后花谢，再养满又能再开 🌻';
  }

  @override
  String get ghelp_wilt_title => '别让植物枯萎';

  @override
  String ghelp_wilt_detail(
      int wiltDays, int deathDays, int hardDays, int hardWater, int hardFert) {
    return '浇水或施肥能刷新计时；$wiltDays 天没浇水就会枯萎，\n枯萎后再拖 $deathDays 天就会枯死；枯萎了也别怕，\n$hardDays 天内浇浇水就能救回来，拖久了要多浇 $hardWater 次、\n再施 $hardFert 次肥。记得常来看看它 🌱';
  }

  @override
  String get ghelp_task_title => '任务打卡与家长核销';

  @override
  String get ghelp_task_detail =>
      '成长任务有两种：\n「开始专注」的任务，达标后自动结算阳光；\n提前结束时，会按实际专注的时间发一部分阳光，也算完成；\n「我做到了」的任务，先记成「等家长确认」，\n爸爸妈妈核销通过后，阳光才真正到账。';

  @override
  String get ghelp_bloom_title => '开花的小惊喜';

  @override
  String ghelp_bloom_detail(int instantSun) {
    return '开花瞬间就有惊喜：至少 +$instantSun ☀，还可能掉大额阳光、\n精品碎片或本物种的种子；\n花期内每天早上都会掉一份晨露奖励，\n前一天浇过水或施过肥就拿得更多，记得来收 🌸';
  }

  @override
  String get ghelp_weed_title => '杂草和害虫';

  @override
  String ghelp_weed_detail(int weedReward, int pestReward) {
    return '花园里偶尔会长杂草、来小害虫（空花盆也会长草长虫），点一点就能除掉；\n除草 +$weedReward ☀、除虫 +$pestReward ☀，除完花园更清爽。';
  }

  @override
  String get ghelp_seed_title => '种子和碎片';

  @override
  String ghelp_seed_detail(int fragmentPremium) {
    return '开花还会掉本物种的种子和精品碎片：\n种子可以在种下时直接当「钱」用，重复的会自动变成碎片；\n精英植物要攒 $fragmentPremium 片碎片才能种。';
  }

  @override
  String get ghelp_capacity_title => '花园容量';

  @override
  String ghelp_capacity_detail(int capacity, int max) {
    return '$capacity / $max 盆';
  }

  @override
  String get ghelp_expand_title => '扩容';

  @override
  String ghelp_expand_detail(int cost, int max) {
    return '点「+」格，花 $cost ☀ 可以多一个花盆（上限 $max 盆）';
  }

  @override
  String get prd_pending_reminder => '这次的阳光奖励还在等你确认哦～';

  @override
  String get prd_avatar_locked_hint => '种下这种植物后可以选它当头像';

  @override
  String get prd_eyecare_not_skippable => '不可跳过，请爱护眼睛';

  @override
  String get prd_eyecare_finish => '跳过护眼休息';

  @override
  String get prd_eyecare_early_title => '还没休息完就结束吗？';

  @override
  String get prd_eyecare_early_body =>
      '护眼还没做完，现在结束就没有小阳光奖励哦。小眼睛要多休息才会亮晶晶，再坚持一下吧！';

  @override
  String get prd_eyecare_early_stay => '再休息一会儿';

  @override
  String get prd_eyecare_early_quit => '确定结束';

  @override
  String get prd_level_locked_title => '尚未解锁称号';

  @override
  String get prd_level_detail_ok => '知道了';

  @override
  String get prd_premium_upsell_hint => '请升级到完整版本功能';

  @override
  String get fx_level_up_title => '解锁新称号！';

  @override
  String get fx_level_up_level_title => '升级啦！';

  @override
  String fx_level_up_multi(int n) {
    return '连升 $n 个称号！';
  }

  @override
  String fx_level_up_level_multi(int n) {
    return '连升 $n 级！';
  }

  @override
  String fx_level_up_perk(Object text) {
    return '本称号专属：$text';
  }

  @override
  String get fx_level_up_perk_locked => ' · 🔒付费解锁';

  @override
  String get shared_edit => '编辑';

  @override
  String get shared_delete => '删除';

  @override
  String get parent_home_title => '家长天地';

  @override
  String get parent_home_back_tooltip => '返回孩子端';

  @override
  String get parent_home_tab_today => '今日';

  @override
  String get parent_home_tab_reward => '奖励';

  @override
  String get parent_home_tab_growth => '成长';

  @override
  String get parent_home_tab_history => '记录';

  @override
  String get parent_home_tab_settings => '设置';

  @override
  String get parent_login_enter_pin => '请输入家长 PIN';

  @override
  String get parent_login_setup_pin => '首次进入，请设置家长 PIN';

  @override
  String get parent_login_btn_enter => '进入';

  @override
  String get parent_login_btn_setup => '设置并进入';

  @override
  String get parent_login_err_short => 'PIN 至少 4 位';

  @override
  String get parent_login_err_wrong => 'PIN 不正确';

  @override
  String get parent_delete_title => '删除入口';

  @override
  String get parent_delete_right_title => '数据删除权（§10.4 C5）';

  @override
  String get parent_delete_right_body => '你拥有删除全部本地数据的权利。删除后所有进度与设置将不可恢复。';

  @override
  String get parent_delete_dlg_title => '删除全部本地数据？';

  @override
  String get parent_delete_dlg_body =>
      '此操作将永久删除：专注记录、阳光账本、植物、成长项、奖励模板、家长 PIN 与所有本地设置，且无法恢复。\n\n建议先「导出成册」留存（导出功能将在 V2 上线）。';

  @override
  String get parent_delete_btn_ok => '确认删除';

  @override
  String get parent_delete_btn_export => '导出成册（V2 上线）';

  @override
  String get parent_delete_export_snack => '导出成册功能将在 V2 上线，请先截图留存';

  @override
  String get parent_delete_btn_all => '删除全部本地数据';

  @override
  String get parent_delete_btn_deleting => '删除中…';

  @override
  String get parent_delete_done_snack => '已删除全部本地数据';

  @override
  String parent_delete_fail_snack(Object error) {
    return '删除失败：$error';
  }

  @override
  String get parent_today_unknown_reward => '未知奖励';

  @override
  String get parent_today_empty => '暂无待确认奖励 🎉';

  @override
  String get parent_today_pending_title => '待确认的成长项';

  @override
  String parent_today_count(int count) {
    return '$count 项';
  }

  @override
  String get parent_today_deleted_task => '（已删除的成长项）';

  @override
  String parent_today_submitted_at(Object time) {
    return '提交于 $time';
  }

  @override
  String parent_today_should_grant(String sun) {
    return '应发 $sun 阳光';
  }

  @override
  String get parent_today_btn_confirm => '确认发放';

  @override
  String get parent_today_btn_reject => '驳回';

  @override
  String get parent_today_reject_title => '驳回这项成长？';

  @override
  String parent_today_reject_body(String name) {
    return '将不发放「$name」的阳光。';
  }

  @override
  String get parent_today_reject_reason => '理由（选填）';

  @override
  String get parent_today_reject_ok => '确认驳回';

  @override
  String parent_today_confirm_ok_snack(String sun, String capped) {
    return '已确认发放，+$sun 阳光 🌻$capped';
  }

  @override
  String parent_today_capped_note(String sun) {
    return '（今日成长奖励已达上限，本次只到账 $sun ☀）';
  }

  @override
  String parent_today_confirm_fail_snack(Object error) {
    return '确认失败：$error';
  }

  @override
  String get parent_today_rejected_snack => '已驳回 🌞 这项不会发阳光';

  @override
  String parent_today_reject_fail_snack(Object error) {
    return '驳回失败：$error';
  }

  @override
  String get parent_today_debug_cap_title => '🧪 调试：跳过 30 分钟限时';

  @override
  String get parent_today_debug_cap_subtitle =>
      '调试期间默认开启（不进限时状态）；关闭后恢复防沉迷拦截。仅调试包可见。';

  @override
  String get parent_today_debug_cap_on_snack => '已跳过 30 分钟限时（调试）';

  @override
  String get parent_today_debug_cap_off_snack => '已恢复 30 分钟限时拦截';

  @override
  String get parent_today_debug_save_fail_snack => '保存失败，请重试';

  @override
  String get parent_verify_cat_self_service => '自服务';

  @override
  String get parent_verify_cat_parent_handled => '家长经手';

  @override
  String parent_verify_cost(int cost) {
    return '$cost 阳光';
  }

  @override
  String parent_verify_meta(String category, String time) {
    return '分类：$category · 申请于 $time';
  }

  @override
  String parent_verify_queue_note(Object pos) {
    return '排队第 $pos 位 · 下月自动释放';
  }

  @override
  String get parent_verify_confirm_title => '确认核销？';

  @override
  String parent_verify_confirm_body(String name, int cost) {
    return '确认为「$name」核销 $cost 阳光？\n核销后将立即从孩子阳光中扣除，且不可撤销。';
  }

  @override
  String get parent_verify_confirm_ok => '确认核销';

  @override
  String get parent_verify_reject_title => '确认拒绝？';

  @override
  String parent_verify_reject_body(String name, int cost) {
    return '拒绝「$name」（$cost 阳光）后将不核销该奖励。\n待核销期间阳光从未被扣除，故孩子阳光不受影响。\n此操作不可撤销。';
  }

  @override
  String get parent_verify_reject_ok => '确认拒绝';

  @override
  String get parent_verify_verified_snack => '已确认兑换 🎉 阳光已扣除';

  @override
  String parent_verify_verify_fail_snack(Object error) {
    return '核销失败：$error';
  }

  @override
  String get parent_verify_rejected_snack => '已拒绝该兑换 🌞 阳光未被扣除';

  @override
  String parent_verify_reject_fail_snack(Object error) {
    return '拒绝失败：$error';
  }

  @override
  String get parent_verify_release_title => '立即发放？';

  @override
  String parent_verify_release_body(String name, int cost) {
    return '确认为「$name」立即发放 $cost 阳光？\n将跳过排队等待，立即从孩子阳光中扣除。';
  }

  @override
  String get parent_verify_release_ok => '立即发放';

  @override
  String get parent_verify_released_snack => '已立即发放 🎉 阳光已扣除';

  @override
  String parent_verify_release_state_fail_snack(Object error) {
    return '无法立即发放：$error';
  }

  @override
  String parent_verify_release_fail_snack(Object error) {
    return '发放失败：$error';
  }

  @override
  String get parent_task_edit_title_new => '新增成长项';

  @override
  String get parent_task_edit_title_edit => '编辑成长项';

  @override
  String get parent_task_edit_name_label => '成长项名称';

  @override
  String get parent_task_edit_subject_label => '科目';

  @override
  String get parent_task_edit_subject_general => '通用';

  @override
  String get parent_task_edit_subject_chinese => '语文';

  @override
  String get parent_task_edit_subject_math => '数学';

  @override
  String get parent_task_edit_subject_english => '英语';

  @override
  String get parent_task_edit_subject_custom => '自定义…';

  @override
  String get parent_task_edit_custom_label => '自定义科目名称';

  @override
  String get parent_task_edit_custom_hint => '例如：科学 / 书法 / 编程';

  @override
  String get parent_task_edit_category_label => '分类';

  @override
  String get parent_task_edit_link_title => '专注联动（自动结算）';

  @override
  String get parent_task_edit_link_subtitle =>
      '勾选后，孩子从这一项点「开始专注」，达标会自动完成并发放阳光，无需手动打卡。';

  @override
  String get parent_task_edit_min_focus_label => '最少专注';

  @override
  String parent_task_edit_minutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String parent_task_edit_reward_fixed(int minutes, int cap) {
    return '奖励固定 = 专注 $minutes 分钟 × 40% = $cap ☀（无需调整）';
  }

  @override
  String get parent_task_edit_reward_label => '阳光奖励';

  @override
  String parent_task_edit_reward_slider(int reward) {
    return '$reward 阳光';
  }

  @override
  String parent_task_edit_reward_range(int min, int max, int def) {
    return '区间 $min–$max ☀（默认 $def）';
  }

  @override
  String get parent_task_edit_repeat_label => '重复规则';

  @override
  String get parent_task_edit_repeat_none => '不重复';

  @override
  String get parent_task_edit_repeat_daily => '每天';

  @override
  String get parent_task_edit_repeat_weekly => '每周';

  @override
  String get parent_task_edit_err_name => '请填写成长项名称';

  @override
  String parent_task_edit_err_reward(int min, int max) {
    return '阳光奖励需在 $min–$max 之间';
  }

  @override
  String get parent_task_edit_err_subject => '请填写自定义科目名称';

  @override
  String parent_task_edit_err_save(Object error) {
    return '保存失败：$error';
  }

  @override
  String get parent_task_edit_btn_save => '保存';

  @override
  String get parent_task_config_title => '成长配置';

  @override
  String get parent_task_wish_link => '关联愿望（可选）';

  @override
  String get parent_task_wish_link_none => '不关联';

  @override
  String get parent_task_config_list_title => '成长任务';

  @override
  String get parent_task_config_empty => '还没有成长项，点右上角「新增成长项」创建一个吧';

  @override
  String get parent_task_config_delete_title => '删除成长项？';

  @override
  String parent_task_config_delete_body(String name) {
    return '确定删除「$name」？已生成的打卡记录会保留。';
  }

  @override
  String parent_task_config_focus_pill(int minutes) {
    return '专注 $minutes 分';
  }

  @override
  String get parent_reward_templates_title => '奖励模板';

  @override
  String get parent_reward_btn_add => '新增奖励';

  @override
  String parent_reward_quota_hint(String reason) {
    return '$reason，删除多余条目后即可新增';
  }

  @override
  String get parent_reward_edit_hint =>
      '点按某条可编辑名称/价格/分类；右侧垃圾桶可删除。改动会同步到孩子端阳光商店。';

  @override
  String get parent_reward_empty => '暂无奖励模板，点「新增奖励」创建';

  @override
  String get parent_reward_delete_title => '删除奖励';

  @override
  String parent_reward_delete_body(String name) {
    return '确定删除「$name」？孩子端阳光商店将不再展示该奖励。';
  }

  @override
  String get parent_reward_edit_title_new => '新增奖励';

  @override
  String get parent_reward_edit_title_edit => '编辑奖励';

  @override
  String get parent_reward_name_label => '奖励名称';

  @override
  String get parent_reward_err_required => '必填';

  @override
  String get parent_reward_cat_self_full => '自服务（看电视/玩平板）';

  @override
  String get parent_reward_content_label => '内容分类';

  @override
  String get parent_reward_cost_label => '阳光价格';

  @override
  String get parent_reward_err_positive => '请输入正整数';

  @override
  String get parent_reward_freq_label => '每周限领次数';

  @override
  String get parent_reward_err_nonneg => '请输入非负整数';

  @override
  String get parent_reward_cooldown_label => '冷却规则';

  @override
  String get parent_reward_cooldown_none => '无冷却';

  @override
  String get parent_reward_cooldown_weekly => '每周限领';

  @override
  String get parent_reward_cooldown_monthly => '每月限领';

  @override
  String get parent_reward_pool_title => '本周阳光预算';

  @override
  String get parent_reward_pool_unit => '阳光';

  @override
  String parent_reward_pool_used_line(int used, int budget) {
    return '已用 $used / 共 $budget 阳光';
  }

  @override
  String parent_reward_pool_unlimited_line(int used) {
    return '本周不限额，已用 $used 阳光（兑换只受阳光余额约束）';
  }

  @override
  String parent_reward_pool_default_note(int low, int mid, String high) {
    return '每周兑换额度默认值：低年级 $low☀ · 中年级 $mid☀ · 高年级$high（兑换只受阳光余额约束）';
  }

  @override
  String parent_reward_pool_load_failed(Object error) {
    return '周阳光池加载失败：$error';
  }

  @override
  String get parent_settings_section_screentime => '防沉迷与作息';

  @override
  String get parent_settings_switch_quiet => '免打扰模式';

  @override
  String get parent_settings_night_title => '夜间边界';

  @override
  String parent_settings_night_subtitle(String time) {
    return '$time 起进入夜间（夜锁生效时间）';
  }

  @override
  String get parent_settings_daily_focus_cap => '每日专注上限（分钟）';

  @override
  String get parent_settings_daily_app_cap => '每日花园、商店使用时长（分钟）';

  @override
  String get parent_settings_rest_after => '每 N 次专注后休息';

  @override
  String get parent_settings_rest_minutes => '休息时长（分钟）';

  @override
  String get parent_settings_section_eyecare => '护眼休息';

  @override
  String get parent_settings_switch_eyecare => '护眼提醒';

  @override
  String get parent_settings_eyecare_subtitle =>
      '专注每满一定时间弹出护眼卡，帮孩子歇歇眼睛（固定 60 秒）';

  @override
  String get parent_settings_eyecare_interval => '护眼触发间隔（每 N 分钟）';

  @override
  String get parent_settings_switch_eyecare_skip => '允许孩子跳过护眼';

  @override
  String get parent_settings_eyecare_skip_subtitle => '关掉后孩子只能完成休息，跳过按钮不生效';

  @override
  String get parent_settings_section_sound => '环境与音效';

  @override
  String get parent_settings_switch_sound => '收集阳光提示音';

  @override
  String get parent_settings_switch_bgm => '背景音乐';

  @override
  String get parent_settings_switch_dark => '深色主题';

  @override
  String get parent_settings_section_lock => '家长锁与赠予';

  @override
  String get parent_settings_reset_pin => '重设家长 PIN';

  @override
  String get parent_settings_grant_title => '赠予阳光';

  @override
  String parent_settings_grant_subtitle(Object daily, Object monthly) {
    return '日上限 $daily / 月上限 $monthly';
  }

  @override
  String get parent_settings_section_data => '数据与隐私';

  @override
  String get parent_settings_entry_delete => '删除入口';

  @override
  String get parent_settings_entry_delete_sub => '删除全部本地数据（§10.4 C5）';

  @override
  String get parent_settings_section_debug => '调试（仅 Debug 构建）';

  @override
  String get parent_settings_pin_dlg_title => '重设家长 PIN';

  @override
  String get parent_settings_pin_dlg_old => '当前 PIN';

  @override
  String get parent_settings_pin_dlg_new => '新 PIN（≥4 位）';

  @override
  String get parent_settings_pin_dlg_ok => '重设';

  @override
  String get parent_settings_pin_too_short_snack => '新 PIN 至少 4 位';

  @override
  String get parent_settings_pin_wrong_snack => '当前 PIN 不正确';

  @override
  String get parent_settings_pin_ok_snack => 'PIN 已重设';

  @override
  String get parent_settings_gift_dlg_title => '赠予阳光';

  @override
  String parent_settings_gift_daily_line(int given, int daily, int remain) {
    return '今日已赠 $given / $daily ☀，还可赠 $remain ☀';
  }

  @override
  String parent_settings_gift_monthly_line(int given, int monthly, int remain) {
    return '本月已赠 $given / $monthly ☀，还可赠 $remain ☀';
  }

  @override
  String get parent_settings_gift_amount_label => '赠予数量';

  @override
  String get parent_settings_gift_err_positive => '请输入正数';

  @override
  String parent_settings_gift_err_over(int max, int day, int month) {
    return '最多可赠 $max ☀（今日剩 $day / 本月剩 $month）';
  }

  @override
  String get parent_settings_gift_btn => '赠予';

  @override
  String parent_settings_gift_daily_cap_snack(int daily) {
    return '今日赠予已达上限（$daily ☀/天），明天再来';
  }

  @override
  String parent_settings_gift_monthly_cap_snack(int monthly) {
    return '本月赠予已达上限（$monthly ☀/月）';
  }

  @override
  String parent_settings_gift_over_snack(int remain) {
    return '超出赠予上限，未赠予（今日剩 $remain ☀）';
  }

  @override
  String parent_settings_gift_ok_snack(int amount, int remain) {
    return '已赠予 $amount ☀，孩子端已到账（今日剩 $remain ☀）';
  }

  @override
  String get parent_settings_debug_member_title => '会员模式（仅调试）';

  @override
  String get parent_settings_debug_member_subtitle => '打开即解锁全部付费功能；重启 App 后失效';

  @override
  String get parent_profile_tier_low => '低年级 · 8 岁及以下';

  @override
  String get parent_profile_tier_mid => '中年级 · 9–12 岁';

  @override
  String get parent_profile_tier_high => '高年级 · 13 岁及以上';

  @override
  String get parent_profile_menu_edit => '编辑';

  @override
  String get parent_profile_menu_delete => '删除';

  @override
  String get parent_profile_menu_create => '新建孩子';

  @override
  String parent_profile_toast_switched(String name) {
    return '已切换到「$name」';
  }

  @override
  String parent_profile_toast_added(String name) {
    return '已添加「$name」';
  }

  @override
  String parent_profile_toast_updated(String name) {
    return '已更新「$name」';
  }

  @override
  String parent_profile_toast_deleted(String name) {
    return '已删除「$name」';
  }

  @override
  String parent_profile_max_toast(int count) {
    return '最多支持 $count 个孩子账户';
  }

  @override
  String get parent_profile_min_toast => '至少保留一个孩子档案';

  @override
  String get parent_profile_create_title => '新建孩子';

  @override
  String get parent_profile_edit_title => '编辑孩子';

  @override
  String get parent_profile_name_label => '孩子名字';

  @override
  String get parent_profile_name_hint => '比如：小向日葵';

  @override
  String get parent_profile_btn_create => '创建';

  @override
  String parent_profile_delete_title(String name) {
    return '删除「$name」？';
  }

  @override
  String get parent_profile_delete_body => '删除后该孩子的档案设置将被移除，且无法恢复。';

  @override
  String get parent_profile_pin_label => '家长 PIN';

  @override
  String get parent_profile_pin_err_empty => '请输入家长 PIN';

  @override
  String get parent_profile_pin_err_wrong => 'PIN 不正确，请重试';

  @override
  String get parent_history_seg_report => '专注报告';

  @override
  String get parent_history_seg_activity => '任务与奖励';

  @override
  String get parent_hist_section_tasks => '成长任务完成记录';

  @override
  String parent_hist_task_tail(int count) {
    return '共 $count 次';
  }

  @override
  String get parent_hist_empty_tasks => '本期间还没有成长项完成记录';

  @override
  String get parent_hist_section_rewards => '奖励兑换记录';

  @override
  String parent_hist_reward_tail(int count, int cost) {
    return '共 $count 次 · 消耗 $cost 阳光';
  }

  @override
  String get parent_hist_empty_rewards => '本期间还没有奖励兑换记录';

  @override
  String get parent_hist_deleted_task => '（已删除的成长项）';

  @override
  String get parent_hist_deleted_reward => '（已删除的奖励）';

  @override
  String parent_hist_done_badge(int count) {
    return '完成 $count 次';
  }

  @override
  String parent_hist_redeem_badge(int count) {
    return '兑换 $count 次';
  }

  @override
  String parent_verify_partial_badge(int percent) {
    return '部分完成 $percent%';
  }

  @override
  String parent_hist_range_multi(String first, String last) {
    return '首次 $first ～ 最近 $last';
  }

  @override
  String parent_hist_cost_line(String range, int cost) {
    return '$range · 消耗 $cost 阳光';
  }

  @override
  String get parent_hist_summary_done => '本期完成成长项';

  @override
  String get parent_hist_summary_redeem => '本期兑换奖励';

  @override
  String get parent_hist_summary_cost => '本期消耗阳光';

  @override
  String get parent_report_error_hint => '报告生成失败，请下拉重试';

  @override
  String get parent_report_period_day => '日';

  @override
  String get parent_report_period_week => '周';

  @override
  String get parent_report_period_month => '月';

  @override
  String get parent_report_period_year => '年';

  @override
  String get parent_report_prev_tooltip => '上一期间';

  @override
  String get parent_report_next_tooltip => '下一期间';

  @override
  String get parent_report_hero_title => '本期间专注';

  @override
  String parent_report_minutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String parent_report_valid_days(int days) {
    return '有效专注日 $days 天';
  }

  @override
  String parent_report_avg_daily(int minutes) {
    return '平均每日 $minutes 分钟';
  }

  @override
  String get parent_report_trend_day => '近 7 日专注分布';

  @override
  String get parent_report_trend_week => '本周专注分布';

  @override
  String get parent_report_trend_month => '本月专注分布（按周）';

  @override
  String get parent_report_trend_year => '本年专注分布（按月）';

  @override
  String get parent_report_stability_title => '专注稳定性 · 近 4 周';

  @override
  String get parent_report_heatmap_title => '专注热力图 · 近 1 年';

  @override
  String get parent_report_eyecare_title => '护眼统计';

  @override
  String get parent_report_eyecare_loading => '护眼统计读取中…';

  @override
  String get parent_report_trend_empty => '本期间还没有专注记录。陪孩子完成一次 15 分钟专注，这里就会亮起来。';

  @override
  String parent_report_label_today(String date) {
    return '今天 · $date';
  }

  @override
  String parent_report_label_yesterday(String date) {
    return '昨天 · $date';
  }

  @override
  String parent_report_label_range(String start, String end) {
    return '$start ～ $end';
  }

  @override
  String parent_report_label_month(int year, int month) {
    return '$year 年 $month 月';
  }

  @override
  String parent_report_label_year(int year) {
    return '$year 年';
  }

  @override
  String get parent_report_wd_mon => '一';

  @override
  String get parent_report_wd_tue => '二';

  @override
  String get parent_report_wd_wed => '三';

  @override
  String get parent_report_wd_thu => '四';

  @override
  String get parent_report_wd_fri => '五';

  @override
  String get parent_report_wd_sat => '六';

  @override
  String get parent_report_wd_sun => '日';

  @override
  String get parent_report_heat_empty => '近 1 年还没有专注记录。';

  @override
  String parent_report_heat_tip(String date, int minutes) {
    return '$date · $minutes 分钟';
  }

  @override
  String parent_report_month_tick(int month) {
    return '$month月';
  }

  @override
  String get parent_report_legend_less => '少';

  @override
  String get parent_report_legend_more => '多';

  @override
  String parent_report_streak_current(int days) {
    return '当前连续 $days 天';
  }

  @override
  String parent_report_streak_longest(int days) {
    return '最长连续 $days 天';
  }

  @override
  String get parent_report_stability_empty => '近 4 周还没有专注记录。';

  @override
  String parent_report_weeks_ago(int count) {
    return '$count 周前';
  }

  @override
  String get parent_report_week_this => '本周';

  @override
  String parent_report_stability_score(int percent) {
    return '稳定性 $percent%';
  }

  @override
  String get parent_report_upsell_title => '解锁深度专注报告';

  @override
  String get parent_report_upsell_subtitle => '近 4 周稳定性 · 全年热力图';

  @override
  String get parent_report_eyecare_completed => '完成护眼';

  @override
  String get parent_report_eyecare_skipped => '跳过护眼';

  @override
  String get parent_report_eyecare_duration => '累计护眼时长';

  @override
  String get parent_report_eyecare_rate => '跳过率';

  @override
  String parent_report_times(int count) {
    return '$count 次';
  }

  @override
  String parent_report_secs(int count) {
    return '$count 秒';
  }

  @override
  String parent_report_minutes_1f(String value) {
    return '$value 分钟';
  }

  @override
  String parent_report_eyecare_skip_note(int count) {
    return '有 $count 次护眼被跳过（跳过的观看时长已如实计入）。';
  }

  @override
  String get premium_table_free_pill => '免费版';

  @override
  String get premium_table_gold_pill => '解锁全部功能 ★';

  @override
  String get premium_table_owned => '已拥有';

  @override
  String get premium_table_band_free => '免费就能用';

  @override
  String get premium_table_row_core => '核心体验全免费';

  @override
  String get premium_table_footnote_core =>
      '专注番茄钟 · 防沉迷作息 · 护眼休息 · 花园养成 · 阳光账本 · 商店兑换 · 40 级专注称号';

  @override
  String get premium_table_band_capacity => '买断解锁 · 更大容量';

  @override
  String get premium_table_band_advanced => '买断解锁 · 进阶能力';

  @override
  String get premium_table_row_report => '家长专注报告';

  @override
  String get premium_table_report_days => '近 7 天';

  @override
  String get premium_table_report_premium => '加月 / 年报告 · 热力图';

  @override
  String get premium_table_row_guard => '守卫战卡券掉落';

  @override
  String premium_table_guard_free(int p) {
    return '券概率 $p%';
  }

  @override
  String premium_table_guard_premium(int c, int d) {
    return '必掉券 · $c% 掉高级宝箱（阳光翻倍 · 含免费券 · 双券 $d%）';
  }

  @override
  String get premium_table_row_energy => '守卫能量点';

  @override
  String premium_table_energy_free(int p) {
    return '每天 $p 颗';
  }

  @override
  String premium_table_energy_premium(int p) {
    return '每天 $p 颗（双倍）';
  }

  @override
  String get premium_table_row_one_click => '花园「一键操作」';

  @override
  String get premium_table_row_pots => '花盆上限';

  @override
  String get premium_table_row_templates => '成长项 / 奖励模板';

  @override
  String get premium_table_row_profiles => '孩子档案';

  @override
  String get premium_table_row_tasks => '成长项模板';

  @override
  String get premium_table_row_rewards => '奖励模板';

  @override
  String get premium_table_row_perks => '称号属性';

  @override
  String premium_table_free_pots(int count) {
    return '$count 个';
  }

  @override
  String premium_table_free_items(int count) {
    return '各 $count 条';
  }

  @override
  String premium_table_free_items_single(int count) {
    return '$count 条';
  }

  @override
  String get premium_table_unlimited => '✓ 不限';

  @override
  String premium_table_max(int count) {
    return '最多 $count';
  }

  @override
  String get premium_table_pots_note => '扩容仍需花阳光';

  @override
  String premium_table_perks_count(int count) {
    return '✓ $count 条';
  }

  @override
  String premium_quota_inline_reason(String limit, int count) {
    return '免费上限 $limit（当前 $count）';
  }

  @override
  String get parent_premium_title => '解锁全部功能';

  @override
  String get parent_premium_hero_subtitle => '一次买断，孩子的专注花园终身盛开';

  @override
  String get parent_premium_pill_unlocked => '已解锁';

  @override
  String get parent_premium_pill_locked => '未解锁';

  @override
  String get parent_premium_gold_pill => '一次买断 · 永久';

  @override
  String get parent_premium_scene_garden_title => '花园更宽敞';

  @override
  String parent_premium_scene_garden_detail(int potMax) {
    return '花盆最多 $potMax 盆 · 一键养护';
  }

  @override
  String get parent_premium_scene_routine_title => '习惯随心配';

  @override
  String get parent_premium_scene_routine_detail => '成长项 / 奖励模板不限量';

  @override
  String get parent_premium_scene_perk_title => '专属成长加成';

  @override
  String parent_premium_scene_perk_detail(int perkCount, int profileMax) {
    return '$perkCount 条称号属性 · 最多 $profileMax 个孩子档案';
  }

  @override
  String get parent_premium_unavailable_title => '暂时连不上商店';

  @override
  String get parent_premium_unavailable_body =>
      '现在无法获取商品信息，不影响你继续使用 App 的其他功能。请检查网络后再试。';

  @override
  String get parent_premium_btn_unlocked_done => '已解锁 · 感谢支持';

  @override
  String get parent_premium_btn_buying => '购买中…';

  @override
  String get parent_premium_btn_unavailable => '暂不可购买';

  @override
  String parent_premium_btn_unlock_now(String price) {
    return '立即解锁 · $price';
  }

  @override
  String get parent_premium_restoring => '恢复中…';

  @override
  String get parent_premium_restore => '恢复购买';

  @override
  String get parent_premium_notes_title => '购买前请知悉';

  @override
  String get parent_premium_note_1 => '一次买断、永久解锁 —— 不是订阅，不会自动续费。';

  @override
  String get parent_premium_note_2 => '同一 Apple ID 换手机 / 卸载重装后，点「恢复购买」即可找回。';

  @override
  String get parent_premium_note_3 =>
      '⚠️ 在 iOS 上购买的内容，无法在 Android 设备上「恢复购买」（反之亦然）。';

  @override
  String get parent_premium_note_4 =>
      '支付通过 Apple App Store 完成，开发者不会接触到你的任何支付信息。';

  @override
  String get parent_premium_snack_unlocked => '已解锁，感谢支持 🌻';

  @override
  String get parent_premium_snack_incomplete => '购买未完成，可稍后再试';

  @override
  String get parent_premium_snack_buy_failed => '购买失败，请稍后重试';

  @override
  String get parent_premium_snack_restored => '已恢复购买，欢迎回来 🌻';

  @override
  String get parent_premium_snack_nothing => '没有找到可恢复的购买记录';

  @override
  String get parent_premium_snack_restore_net => '恢复失败，请检查网络后重试';

  @override
  String get parent_premium_snack_restore_failed => '恢复失败，请稍后重试';

  @override
  String get parent_premium_code_btn_unlock => '输入激活码解锁';

  @override
  String get parent_premium_code_activating => '激活中…';

  @override
  String get parent_premium_code_dialog_title => '输入激活码';

  @override
  String get parent_premium_code_dialog_hint => '请粘贴在官网购买后收到的激活码，大小写与字符都要完整。';

  @override
  String get parent_premium_code_dialog_field => '激活码';

  @override
  String get parent_premium_code_dialog_paste => '从剪贴板粘贴';

  @override
  String get parent_premium_code_dialog_cancel => '取消';

  @override
  String get parent_premium_code_dialog_confirm => '解锁';

  @override
  String get parent_premium_code_snack_already => '你已经解锁过了，无需再次输入 🌻';

  @override
  String get parent_premium_code_snack_malformed => '激活码格式不对，请完整复制';

  @override
  String get parent_premium_code_snack_invalid => '激活码无效，请核对后再试';

  @override
  String get parent_premium_code_snack_retry => '激活失败，请稍后重试或联系我们';

  @override
  String get parent_premium_code_snack_paste_empty => '剪贴板里没有文字';

  @override
  String get parent_premium_note_android =>
      '安卓版由官网直供：付款后你会收到一枚激活码，点「输入激活码解锁」即可解锁。';

  @override
  String parent_premium_redeem_serial_label(int serial) {
    return '激活码 #$serial';
  }

  @override
  String get parent_premium_alipay_btn_buy => '支付宝购买 ¥49.90';

  @override
  String get parent_premium_alipay_btn_continue => '继续支付';

  @override
  String get parent_premium_alipay_btn_reorder => '重新下单';

  @override
  String get parent_premium_alipay_code_entry => '输入激活码';

  @override
  String get parent_premium_alipay_reclaim => '已付款但未解锁？重新领取';

  @override
  String get parent_premium_alipay_phase_awaiting => '订单已创建，请在支付宝完成付款';

  @override
  String get parent_premium_alipay_phase_paid => '支付已提交，正在确认结果，请勿关闭页面';

  @override
  String get parent_premium_alipay_phase_issuing => '正在为你开通，请稍候';

  @override
  String get parent_premium_alipay_phase_unlocked => '已解锁，感谢支持！';

  @override
  String get parent_premium_alipay_phase_expired => '订单已超时，请重新下单';

  @override
  String get parent_premium_alipay_phase_duplicate => '你已经解锁过了，无需重复操作';

  @override
  String get parent_premium_alipay_err_pool => '暂时无法购买，请联系客服';

  @override
  String get parent_premium_alipay_err_token => '领取凭据不匹配，请联系客服';

  @override
  String get parent_premium_alipay_err_retry => '稍后重试或联系我们';

  @override
  String get parent_premium_alipay_note_refund => '虚拟商品激活后不支持退款';

  @override
  String get parent_reward_category_label => '分类';

  @override
  String get shared_lang_zh_name => '简体中文';

  @override
  String get shared_task_category_other => '其他';

  @override
  String get shared_task_category_learning => '学习';

  @override
  String get shared_task_category_sports => '运动';

  @override
  String get shared_task_category_life => '生活';

  @override
  String get shared_task_category_habit => '习惯';

  @override
  String get shared_task_category_wish => '许愿';

  @override
  String get shared_reward_content_other => '其他';

  @override
  String get shared_reward_content_snacks => '零食';

  @override
  String get shared_reward_content_play => '游玩';

  @override
  String get shared_reward_content_entertainment => '娱乐';

  @override
  String get shared_reward_content_toys => '玩具';

  @override
  String get shared_reward_content_books => '阅读';

  @override
  String get shared_species_sunflower => '向日葵';

  @override
  String get shared_species_moon_orchid => '月光兰';

  @override
  String get shared_species_tomato => '番茄';

  @override
  String get shared_species_strawberry => '草莓';

  @override
  String get shared_species_coral_orchid => '珊瑚岭兰';

  @override
  String get shared_species_jade_hydrangea => '翡翠绣球';

  @override
  String get shared_species_grape => '葡萄';

  @override
  String get shared_species_rose => '玫瑰';

  @override
  String get shared_species_lotus => '荷花';

  @override
  String get shared_species_blueberry => '蓝莓';

  @override
  String get shared_species_rafflesia => '大王花';

  @override
  String get shared_species_flame_flower => '火焰花';

  @override
  String get shared_species_golden_lotus => '地涌金莲';

  @override
  String get shared_species_cactus => '仙人掌';

  @override
  String get shared_species_anemone_grass => '海葵草';

  @override
  String get shared_weekday_mon => '周一';

  @override
  String get shared_weekday_tue => '周二';

  @override
  String get shared_weekday_wed => '周三';

  @override
  String get shared_weekday_thu => '周四';

  @override
  String get shared_weekday_fri => '周五';

  @override
  String get shared_weekday_sat => '周六';

  @override
  String get shared_weekday_sun => '周日';

  @override
  String parent_report_bucket_week(int index) {
    return '第$index周';
  }

  @override
  String shared_perk_water_discount(int value) {
    return '浇水消耗 −$value';
  }

  @override
  String shared_perk_fertilize_discount(int value) {
    return '施肥消耗 −$value';
  }

  @override
  String shared_perk_weed_bonus(int value) {
    return '除草奖励 +$value';
  }

  @override
  String shared_perk_pest_bonus(int value) {
    return '除虫奖励 +$value';
  }

  @override
  String shared_perk_bloom_bonus(int value) {
    return '开花阳光 +$value';
  }

  @override
  String shared_perk_dew_bonus(int value) {
    return '晨露阳光 +$value';
  }

  @override
  String shared_perk_eyecare_bonus(int value) {
    return '护眼奖励 +$value';
  }

  @override
  String shared_perk_expand_discount(int value) {
    return '花盆扩容 −$value';
  }

  @override
  String shared_perk_shovel_refund(int value) {
    return '铲除退款 +$value';
  }

  @override
  String shared_duration_minutes(int m) {
    return '$m 分钟';
  }

  @override
  String shared_duration_hours(int h) {
    return '$h 小时';
  }

  @override
  String shared_duration_hours_minutes(int h, int m) {
    return '$h 小时 $m 分钟';
  }

  @override
  String shared_level_gap_next(int n, String duration) {
    return '距 Lv.$n 还差 $duration';
  }

  @override
  String shared_level_gap_max(String title) {
    return '已是最高称号 · $title';
  }

  @override
  String shared_reward_weekly_limit(int remaining) {
    return '周限 $remaining 次';
  }

  @override
  String get shared_reward_unlimited => '不限次数';

  @override
  String get shared_plant_err_species_not_found => '未找到该植物物种';

  @override
  String shared_plant_err_pot_out_of_capacity(int pot, int capacity) {
    return '花盆序号超出容量（$pot / $capacity）';
  }

  @override
  String shared_plant_err_pot_occupied(int pot) {
    return '花盆 #$pot 已被占用，请先清理';
  }

  @override
  String get shared_plant_err_premium_fragments_only => '精英植物只能用碎片兑换';

  @override
  String get shared_plant_err_seed_empty => '种子已用完，去开花收集新的种子吧';

  @override
  String shared_plant_err_sunlight_not_enough(int short) {
    return '阳光不足，还差 $short 阳光';
  }

  @override
  String shared_plant_err_fragments_not_enough(int short) {
    return '碎片不足，还差 $short 片';
  }

  @override
  String get shared_plant_err_care_state_invalid => '仅成长中/开花/枯萎植物可养护';

  @override
  String shared_plant_err_water_daily_limit(int max) {
    return '今日浇水已达 $max 次上限';
  }

  @override
  String shared_plant_err_water_interval(int interval, int wait) {
    return '浇水间隔需 $interval 分钟，还需 $wait 分钟';
  }

  @override
  String shared_plant_err_fertilize_daily_limit(int max) {
    return '今日施肥已达 $max 次上限';
  }

  @override
  String get shared_plant_err_plant_not_found => '植物不存在';

  @override
  String get shared_plant_err_already_wilted => '这株已经枯萎了，不用清理啦';

  @override
  String get shared_plant_err_no_weed => '这盆没有杂草哦';

  @override
  String get shared_plant_err_no_pest => '这盆没有害虫哦';

  @override
  String shared_plant_err_garden_full(int limit) {
    return '花园已达当前档位容量上限（$limit 盆），解锁可扩容';
  }

  @override
  String get shared_plant_err_reward_not_mature => '奖励还没成熟，或已经被领取啦';

  @override
  String get shared_checkin_err_linked_auto => '这个成长项要在专注里自动完成哦';

  @override
  String get shared_checkin_err_already_done => '这个成长项今天已经做到啦';

  @override
  String get shared_checkin_err_not_linked => '非联动成长项不能走专注结算';

  @override
  String get shared_checkin_err_session_not_today => '这次专注不在今天，不能结算今天的成长项';

  @override
  String get shared_checkin_err_session_used => '这次专注已经结算过成长项啦';

  @override
  String get shared_checkin_err_not_found => '找不到这条记录，可能已被删除';

  @override
  String get shared_checkin_err_already_verified => '这条记录已经处理过啦，不能重复核销';

  @override
  String get shared_checkin_err_already_rejected => '这条记录已经处理过啦，不能重复处理';

  @override
  String get shared_checkin_err_race => '这条记录刚刚已经被处理过了';

  @override
  String get seed_task_homework => '完成学校作业';

  @override
  String get seed_task_math => '练习数学口算';

  @override
  String get seed_task_read => '阅读 20 分钟';

  @override
  String get seed_task_rope_skip => '1分钟跳绳170个以上';

  @override
  String get seed_task_chores => '帮助家长打扫卫生';

  @override
  String get seed_reward_snack => '小零食';

  @override
  String get seed_reward_extra_play => '睡前多玩10分钟';

  @override
  String get seed_reward_cartoon => '看一集动画片';

  @override
  String get seed_reward_toy => '买一个小玩具';

  @override
  String get seed_reward_weekend_outing => '周末出去玩';

  @override
  String get shared_child_default_name => '孩子';

  @override
  String get child_hist_ref_focus => '专注产出';

  @override
  String get child_hist_ref_focus_session => '专注';

  @override
  String get child_hist_ref_focus_task_reward => '专注任务奖励';

  @override
  String get child_hist_ref_task_checkin => '成长项奖励';

  @override
  String get child_hist_ref_plant_plant => '种植植物';

  @override
  String get child_hist_ref_plant_water => '浇水';

  @override
  String get child_hist_ref_plant_fertilize => '施肥';

  @override
  String get child_hist_ref_plant_revive => '救回植物';

  @override
  String get child_hist_ref_plant_expand => '花园扩容';

  @override
  String get child_hist_ref_plant_weed => '拔草';

  @override
  String get child_hist_ref_plant_pest => '除虫';

  @override
  String get child_hist_ref_plant_death_refund => '植物死亡返还';

  @override
  String get child_hist_ref_eye_care_break => '护眼';

  @override
  String get child_hist_ref_plant_shovel_refund => '铲除返还';

  @override
  String get child_hist_ref_bloom_reward => '开花奖励';

  @override
  String get child_hist_ref_bloom_reward_24h => '花开回访奖励';

  @override
  String get child_hist_ref_redeem => '兑换奖励';

  @override
  String get child_hist_ref_redemption => '兑换奖励';

  @override
  String get child_hist_ref_queue_release => '阳光池释放';

  @override
  String get child_hist_ref_parent_gift => '家长赠予';

  @override
  String get child_hist_ref_debug_grant => '调试发放';

  @override
  String get child_hist_ref_focus_level_up => '专注升级';

  @override
  String get child_hist_ref_guard_pay => '请守卫出手';

  @override
  String get child_hist_ref_guard_win => '赶跑偷菜贼';

  @override
  String get child_hist_ref_guard_stolen => '被偷菜贼偷走';

  @override
  String get child_eyecare_seg_default => '跟着动画一起做，保护眼睛';

  @override
  String get shared_perk_name_eye_care => '护眼';

  @override
  String get shared_perk_name_water => '浇水';

  @override
  String get shared_perk_name_fertilize => '施肥';

  @override
  String get shared_perk_name_weed => '除草';

  @override
  String get shared_perk_name_pest => '除虫';

  @override
  String get shared_perk_name_bloom => '绽放';

  @override
  String get shared_perk_name_dew => '晨露';

  @override
  String get shared_perk_name_pot_expand => '扩盆';

  @override
  String get shared_perk_name_shovel => '铲除';

  @override
  String get shared_default_child_name => '孩子';

  @override
  String get shared_title_lv1 => '专注小萌芽';

  @override
  String get shared_title_lv5 => '专注小苗苗';

  @override
  String get shared_title_lv10 => '静心小书童';

  @override
  String get shared_title_lv15 => '时光小卫士';

  @override
  String get shared_title_lv20 => '专心小骑士';

  @override
  String get shared_title_lv25 => '守时小星使';

  @override
  String get shared_title_lv30 => '专注小法师';

  @override
  String get shared_title_lv35 => '星辰守护者';

  @override
  String get shared_title_lv40 => '时光大贤者';

  @override
  String get species_lore_sunflower_intro => '跟着太阳转头的金脸盘';

  @override
  String get species_lore_sunflower_story =>
      '小向日葵每天仰着头看太阳，太阳去哪儿它就看哪儿，慢慢就长出了金灿灿的圆脸盘，成了花园里最亮的小太阳。';

  @override
  String get species_lore_tomato_intro => '一串串红红的小灯笼';

  @override
  String get species_lore_tomato_story =>
      '番茄小时候是绿色的，晒着晒着就害羞起来，脸越来越红，熟透了就像小灯笼一样挂在枝头。';

  @override
  String get species_lore_strawberry_intro => '带芝麻点的心形果子';

  @override
  String get species_lore_strawberry_story =>
      '草莓身上布满了小芝麻——其实每粒「芝麻」都是一颗真正的小种子，一颗草莓能藏两百粒种子呢！';

  @override
  String get species_lore_moon_orchid_intro => '月光下才肯开放';

  @override
  String get species_lore_moon_orchid_story =>
      '月光兰白天呼呼大睡，月亮升起才轻轻张开花瓣，把月光酿成淡淡的香气，陪小朋友甜甜入睡。';

  @override
  String get species_lore_coral_orchid_intro => '像海底珊瑚一样粉';

  @override
  String get species_lore_coral_orchid_story =>
      '传说它是海里的珊瑚上岸做的梦，梦里开出了粉色的花，从此叶子间总藏着小海螺的悄悄话。';

  @override
  String get species_lore_jade_hydrangea_intro => '许多小花抱成一个大球';

  @override
  String get species_lore_jade_hydrangea_story =>
      '翡翠绣球由几十朵小花手拉手抱成一团，风再大也吹不散，因为它相信：团结的花最漂亮。';

  @override
  String get species_lore_grape_intro => '一串串紫珍珠';

  @override
  String get species_lore_grape_story =>
      '葡萄是爬藤小能手，天生带着「小卷须」当抓手，一格一格往上爬。它结果不像别的花先开花后长果——葡萄的小花还没张开，果子就悄悄冒出来啦。';

  @override
  String get species_lore_rose_intro => '带刺的小卫士';

  @override
  String get species_lore_rose_story =>
      '玫瑰身上的小刺是它的「铠甲」，专门保护软软的花瓣不被小动物一口吃掉。我们闻到的玫瑰香，是花瓣里藏着的小油滴在悄悄散发——要好多好多花瓣，才能收满一小瓶玫瑰香水呢。';

  @override
  String get species_lore_lotus_intro => '泥里长出的花';

  @override
  String get species_lore_lotus_story =>
      '荷花的根扎在黑黑的泥里，叶子却要一路伸到水面上晒太阳。荷叶表面有一层看不见的蜡，水珠落上去会变成圆圆的小球滚下来，顺手把灰尘也带走了——所以荷叶总是干干净净的。';

  @override
  String get species_lore_blueberry_intro => '蓝色的小圆球';

  @override
  String get species_lore_blueberry_story =>
      '蓝莓的蓝，一半来自果皮本身，一半来自表面那层薄薄的白霜。白霜像给果子穿的防晒衣，能挡住最烈的太阳。所以摘蓝莓的时候别把它搓掉——白霜越完整，果子越新鲜。';

  @override
  String get species_lore_rafflesia_intro => '比小桌子还大的花';

  @override
  String get species_lore_rafflesia_story =>
      '大王花是世界上最大的花之一，一朵就能铺满小桌面。它没有叶子，也不自己晒太阳，而是住在藤蔓里，借藤蔓送来的养分长大。开花时它会散出特别的气味，引来小苍蝇帮它传粉；花期很短，能遇见它盛开可要好好看看哦。';

  @override
  String get species_lore_flame_flower_intro => '火焰般的花瓣';

  @override
  String get species_lore_flame_flower_story =>
      '火焰花的种子小小的，像一粒藏着火苗的芝麻。它最喜欢暖暖的阳光，太阳去哪儿，它就朝哪儿慢慢长。等花瓣张开，红红橙橙像一小簇安静的火苗——摸上去却是软软的哦。';

  @override
  String get species_lore_golden_lotus_intro => '金色苞片层层叠叠像小莲花';

  @override
  String get species_lore_golden_lotus_story =>
      '地涌金莲的种子睡在泥土里，喝饱水就慢慢探出嫩芽。它的金黄色苞片一层叠着一层，像一座小莲花宝座。风一吹它就轻轻摇晃，好像在跟小朋友点头打招呼。';

  @override
  String get species_lore_cactus_intro => '沙漠里把水存在身体里';

  @override
  String get species_lore_cactus_story =>
      '仙人掌住在又干又热的沙漠里，那里很少下雨。它把喝到的小水珠悄悄存进胖胖的身体里，慢慢用上好多天。身上的小刺不是坏脾气，是帮它省水、保护自己的「小铠甲」哦。';

  @override
  String get species_lore_anemone_grass_intro => '水中摇曳像海葵的触手';

  @override
  String get species_lore_anemone_grass_story =>
      '海葵草住在清清的水里，细细的叶子随着水波轻轻摇呀摇，像海葵伸出的小触手。小鱼游过来，它就晃一晃，好像在水里跳舞。它的种子泡在水里发芽，和别的小植物很不一样呢。';

  @override
  String get species_lore_fallback_intro => '花园里的小植物';

  @override
  String get species_lore_fallback_story => '每种植物都有自己的小故事，等着你去发现哦。';

  @override
  String get praise_phrase_1 => '真棒！你又专注地完成了一段时光！';

  @override
  String get praise_phrase_2 => '太厉害了，向日葵为你开心！';

  @override
  String get praise_phrase_3 => '你的专注力又变强了一点点！';

  @override
  String get praise_phrase_4 => '坚持就是超能力，你做到了！';

  @override
  String get praise_phrase_5 => '今天也是闪闪发光的一天！';

  @override
  String get praise_phrase_6 => '了不起！离满罐阳光又近了一步！';

  @override
  String get praise_phrase_7 => '你认真起来的样子真好看！';

  @override
  String get praise_phrase_8 => '每一次专注，都让你更棒！';

  @override
  String get praise_phrase_9 => '向日葵说：谢谢你陪我一起努力！';

  @override
  String get praise_phrase_10 => '哇，你比昨天更专注了！';

  @override
  String get praise_phrase_11 => '小小的坚持，大大的成长！';

  @override
  String get praise_phrase_12 => '你是最棒的小太阳！';

  @override
  String get praise_phrase_13 => '完成得真好，给自己一个大大的赞吧！';

  @override
  String get praise_phrase_14 => '专注的时刻，就是你发光的时刻！';

  @override
  String get praise_phrase_15 => '又收获一份阳光，继续加油哦！';

  @override
  String get praise_phrase_16 => '又完成了一次专注挑战，真了不起！';

  @override
  String get praise_phrase_17 => '你的努力，向日葵都看在眼里啦！';

  @override
  String get praise_phrase_18 => '棒极了！明天也要一起加油呀！';

  @override
  String get praise_phrase_19 => '每一分专注，都会开出美丽的花！';

  @override
  String get praise_phrase_20 => '你专注的样子，比阳光还耀眼！';

  @override
  String get parent_settings_section_about => '关于与反馈';

  @override
  String get parent_settings_version_title => '版本';

  @override
  String get parent_settings_contact_title => '联系开发者';

  @override
  String get parent_settings_contact_sub => '有问题、建议或发现 bug，发邮件给我';

  @override
  String get parent_settings_website_title => '官方网站';

  @override
  String get parent_settings_website_sub => '使用说明、更新记录与隐私政策';

  @override
  String get parent_settings_icp_filing_title => 'APP 备案号';

  @override
  String get parent_settings_icp_filing_sub => '冀ICP备2026053142号-1A';

  @override
  String parent_settings_contact_mail_subject(String version) {
    return '小小葵番茄钟 反馈 v$version';
  }

  @override
  String parent_settings_contact_mail_body(String version, String platform) {
    return '请在这行下面写下你遇到的问题或建议：\n\n\n\n——\n版本：$version\n平台：$platform';
  }

  @override
  String parent_settings_open_failed(String target) {
    return '打不开外部应用，请手动操作：$target';
  }

  @override
  String get garden_pot_locked_hint => '这里还能再种更多花！跟爸爸妈妈说说，请他们帮你解锁更多花盆 🌻';

  @override
  String get weather_sunny => '阳光明媚';

  @override
  String get weather_breeze => '微风';

  @override
  String get weather_cloudy => '多云';

  @override
  String get weather_overcast => '阴天';

  @override
  String get weather_light_rain => '小雨';

  @override
  String get weather_drought => '干旱';

  @override
  String get weather_wind => '大风';

  @override
  String get weather_cold => '极寒';

  @override
  String get weather_rainstorm => '暴雨';

  @override
  String get garden_weather_hint_sunny => '浇浇水，晒晒太阳';

  @override
  String get garden_weather_hint_breeze => '风很舒服，浇浇水';

  @override
  String get garden_weather_hint_cloudy => '慢慢长，浇点水';

  @override
  String get garden_weather_hint_overcast => '太阳躲起来了';

  @override
  String get garden_weather_hint_light_rain => '雨在帮忙，少浇点';

  @override
  String get garden_weather_hint_drought => '浇水';

  @override
  String get garden_weather_hint_rainstorm => '施肥';

  @override
  String get garden_weather_banner_todo_drought => '今天很干，给花浇点水，再搭个遮阳棚吧';

  @override
  String get garden_weather_banner_todo_wind => '今天风大，立一块挡风板护住花';

  @override
  String get garden_weather_banner_todo_cold => '今天很冷，给花盖上保温棚吧';

  @override
  String get garden_weather_banner_todo_rainstorm => '今天下暴雨，施点肥 + 搭个遮雨棚';

  @override
  String get garden_weather_banner_done_drought => '浇好啦，花喝饱了 👍';

  @override
  String get garden_weather_banner_done_wind => '挡风板立好了 👍';

  @override
  String get garden_weather_banner_done_cold => '盖好被子啦，暖暖的 👍';

  @override
  String get garden_weather_banner_done_rainstorm => '遮雨棚搭好啦 👍';

  @override
  String get garden_weather_guide_sunny => '阳光满满，花儿长得快！';

  @override
  String get garden_weather_guide_breeze => '微风轻轻吹，照顾花儿的好日子~';

  @override
  String get garden_weather_guide_cloudy => '凉凉的，花儿喝水慢，少浇一点哦。';

  @override
  String get garden_weather_guide_overcast => '阴天，花儿不怎么渴，少浇点水。';

  @override
  String get garden_weather_guide_light_rain => '小雨帮浇花，浇一次就够啦。';

  @override
  String get garden_weather_guide_drought => '太晒太干啦，搭上遮阳棚，植物成长进度会受到保护。';

  @override
  String get garden_weather_guide_wind => '风好大呀，搭上挡风板，植物成长进度会受到保护。';

  @override
  String get garden_weather_guide_cold => '要上冻啦，搭上保温棚，植物成长进度会受到保护。';

  @override
  String get garden_weather_guide_rainstorm => '暴雨来啦，搭上遮雨棚，植物成长进度会受到保护。';

  @override
  String get garden_weather_growth_sunny => '今天花儿长得更快哦！';

  @override
  String get garden_weather_growth_breeze => '花儿长得比平时快一点点～';

  @override
  String get garden_weather_growth_cloudy => '花儿长得慢一点点。';

  @override
  String get garden_weather_growth_overcast => '花儿长得慢一点点。';

  @override
  String get garden_weather_growth_light_rain => '花儿长得快一点点。';

  @override
  String get garden_weather_growth_drought => '花儿几乎不长，浇水最管用！';

  @override
  String get garden_weather_growth_wind => '花儿长得慢一点点。';

  @override
  String get garden_weather_growth_cold => '有点冷，花儿长得慢一点，施肥最管用哦！';

  @override
  String get garden_weather_growth_rainstorm => '花儿长得慢一些，记得施肥哦。';

  @override
  String get garden_weather_action_drought => '植物极度口渴，记得多浇水哦';

  @override
  String get garden_weather_action_rainstorm => '雨水替你浇花啦，记得施一次肥哦';

  @override
  String get garden_weather_protected => '已获保护';

  @override
  String get garden_weather_dialog_close => '知道啦';

  @override
  String garden_weather_dialog_tomorrow(String name) {
    return '明天 · $name';
  }

  @override
  String get garden_shelter_shade => '遮阳棚';

  @override
  String get garden_shelter_rain => '遮雨棚';

  @override
  String get garden_shelter_wind => '挡风板';

  @override
  String get garden_shelter_warm => '保温棚';

  @override
  String garden_shelter_confirm_title(String name) {
    return '要搭$name吗？';
  }

  @override
  String get garden_shelter_confirm_message => '搭上它，今天的花就不怕啦。棚只管今天，明天要重新搭。';

  @override
  String get garden_shelter_confirm_ok => '搭起来';

  @override
  String get garden_shelter_row_cost => '本次花费';

  @override
  String get garden_shelter_done => '已搭好';

  @override
  String get garden_shelter_already => '今天已经搭好啦 👍';

  @override
  String get garden_shelter_bought_shade => '遮阳棚搭好啦 👍';

  @override
  String get garden_shelter_bought_rain => '遮雨棚搭好啦 👍';

  @override
  String get garden_shelter_bought_wind => '挡风板立好啦 👍';

  @override
  String get garden_shelter_bought_warm => '保温棚盖好啦 👍';

  @override
  String get garden_help_weather_intro_title => '花园天气';

  @override
  String get garden_help_weather_intro_body =>
      '花园每天都有不一样的天气。晴天花儿长得快，阴天会慢一点；小雨会帮忙浇花，浇一次水就够啦，暴雨天雨水代劳，不用你浇水。遇到干旱、大风、极寒、暴雨这些极端天气也别担心——点右上角的天气图标，买好保护道具就完成保护啦。想知道今天是什么天气，点一下右上角的天气图标就知道啦！';

  @override
  String get garden_help_weather_title => '天气';

  @override
  String get garden_help_weather_body =>
      '花园每天有一种天气。遇上干旱、大风、极寒、暴雨，花会难受一点——花 10 ☀ 搭上对应的棚，今天就不会被扣成长。棚只管今天。';

  @override
  String get parent_editor_section_basic => '基本信息';

  @override
  String get parent_editor_section_focus_reward => '专注与奖励';

  @override
  String get parent_editor_section_repeat => '重复';

  @override
  String get parent_editor_section_redeem => '兑换规则';

  @override
  String get garden_care_water_disabled_rainstorm => '今天下暴雨，雨水帮你浇好啦，不用再浇～';

  @override
  String get garden_care_water_disabled_light_rain => '今天只有小雨，浇一次就够啦～';

  @override
  String get garden_care_water_disabled_quota => '今天已经浇够啦，明天再来～';

  @override
  String get garden_care_fertilize_disabled_quota => '今天已经施过肥啦，明天再来～';

  @override
  String get garden_batch_none_water_rainstorm => '雨已经把花浇过啦，今天不用一键浇水';

  @override
  String get guard_thief_name_sun_rat => '馋光鼠';

  @override
  String get guard_thief_name_leaf_bug => '食叶虫';

  @override
  String get guard_thief_name_sneak_thief => '贪婪鼬';

  @override
  String get guard_drop_name_water_voucher => '浇水券';

  @override
  String get guard_drop_name_labor_voucher => '劳动券';

  @override
  String get guard_drop_name_fertilize_voucher => '施肥券';

  @override
  String get guard_drop_name_focus_meal => '专注加餐券';

  @override
  String get guard_drop_name_focus_boost => '专注放大券';

  @override
  String get guard_drop_name_free_water => '免费浇水券';

  @override
  String get guard_drop_name_free_fertilize => '免费施肥券';

  @override
  String get guard_drop_name_free_water_3 => '免费浇水券（3 次）';

  @override
  String get guard_drop_name_free_fertilize_2 => '免费施肥券（2 次）';

  @override
  String get guard_pill_pending => '偷菜贼来了，现在赶跑它吧';

  @override
  String get guard_pill_pending_free => '用专注能量赶跑它（免费）';

  @override
  String get guard_pill_fighting => '守卫正在赶走它…';

  @override
  String get guard_pill_claimed => '今天的菜守住了';

  @override
  String guard_pill_no_balance(int n) {
    return '还差 $n 阳光';
  }

  @override
  String guard_no_battle_resource_hint(int cost, String focus) {
    return '没有能量点，也没有 $cost 阳光，先$focus获得能量或阳光吧';
  }

  @override
  String get guard_pill_free_ride => '向日葵战士自己顶班，今天不用管';

  @override
  String get guard_scene_start => '开始守卫';

  @override
  String get guard_scene_done => '成功守卫';

  @override
  String get guard_scene_continue => '继续守卫';

  @override
  String get guard_tutorial_title => '守卫怎么玩？';

  @override
  String get guard_tutorial_body =>
      '认真专注满 15 分钟，就能攒 1 个能量点，一天最多攒 2 个。有能量点，向日葵战士就能免费出击，帮你赶跑偷菜的怪物！战斗中，点击屏幕上的阳光胶囊，就能帮助向日葵战士发动攻击，赶跑偷菜的怪物！';

  @override
  String guard_tutorial_paid_hint(int cost) {
    return '没有能量点也可以花 $cost 个阳光请战士帮忙哦。';
  }

  @override
  String get guard_tutorial_ok => '知道了';

  @override
  String get guard_energy_bubble => '专注满 15 分钟 = 1 个能量点，每天最多 2 个';

  @override
  String get guard_battle_victory_banner => '怪物全赶跑了！';

  @override
  String get guard_battle_retreat_banner => '时间到，剩下的怪物撤退了';

  @override
  String get guard_first_plant_title => '花园守卫来啦！';

  @override
  String get guard_first_plant_body =>
      '花园里有了新的植物，听说会有小动物想来偷吃。不过别担心——向日葵战士会帮你守护花园的！';

  @override
  String get guard_chest_name_normal => '宝箱';

  @override
  String get guard_chest_name_premium => '高级宝箱';

  @override
  String get guard_chest_tap_hint => '点一下打开';

  @override
  String get guard_debug_chest_tier_auto => '宝箱档位：自动（跟随当日落盘档位）';

  @override
  String get guard_debug_chest_tier_normal => '宝箱档位：强制普通（只换演出，奖励仍按当日落盘值）';

  @override
  String get guard_debug_chest_tier_premium => '宝箱档位：强制高级（只换演出，奖励仍按当日落盘值）';

  @override
  String get guard_result_premium_chest => '高级宝箱 ×2';

  @override
  String get guard_result_reward_fragment => '植物碎片';

  @override
  String get guard_result_reward_seed => '种子';

  @override
  String guard_result_seed(String species) {
    return '$species种子';
  }

  @override
  String get guard_result_title => '花园守卫成功，赶走了贪吃的小动物';

  @override
  String get guard_result_title_defeat => '守卫失败，怪物偷走了阳光！';

  @override
  String guard_result_gain(int sun) {
    return '拿回 $sun 阳光';
  }

  @override
  String guard_result_stolen(int sun) {
    return '被偷菜贼偷走了 $sun 阳光';
  }

  @override
  String get guard_pill_teach_text => '点这个阳光胶囊，帮向日葵战士发射阳光打跑小偷！';

  @override
  String guard_result_drop(String drop) {
    return '还捡到 $drop';
  }

  @override
  String get guard_result_nothing => '这次什么都没捡到，但菜保住了';

  @override
  String get guard_result_rare => '恭喜获得稀有奖励！';

  @override
  String get guard_result_rewards => '战斗奖励';

  @override
  String get guard_result_reward_sun => '阳光';

  @override
  String get guard_intro_open => '查看玩法说明';

  @override
  String get guard_intro_title => '花园守卫怎么玩';

  @override
  String get guard_intro_howto_title => '怎么打';

  @override
  String get guard_intro_howto_body =>
      '点「开始守卫」派出向日葵战士，再点击右上方的阳光胶囊，帮战士发射阳光子弹，在小怪碰到菜之前把它们全部打跑！';

  @override
  String get guard_intro_energy_title => '能量点是什么';

  @override
  String get guard_intro_energy_body_free =>
      '能量点是你今天专注赢来的免费出战次数——认真专注满 15 分钟攒 1 个，免费一天最多 1 个。没有能量点也能守卫——花 10 阳光请战士出战就行。';

  @override
  String get guard_intro_energy_body_premium =>
      '能量点是你今天专注赢来的免费出战次数——认真专注满 15 分钟攒 1 个，一天最多 2 个。没有能量点也能守卫——花 10 阳光请战士出战就行。';

  @override
  String get guard_energy_locked_hint => '完整版每天有 2 颗能量点哦';

  @override
  String get guard_intro_reward_title => '打赢有什么';

  @override
  String get guard_intro_reward_body =>
      '赶走小怪能拿到阳光奖励；运气好的话，还会随机掉落花园道具券（浇水券、施肥券……），帮你把花园护理得更好。';

  @override
  String get guard_intro_risk_title => '今天不打会怎样';

  @override
  String get guard_intro_risk_body =>
      '小怪会一直往菜地逼近。今天不打的话，被偷走的阳光和成长进度，第二天打开花园时就会真的扣掉——所以每天都要记得回来守卫哦！';

  @override
  String get guard_settle_title => '昨晚小怪来过了';

  @override
  String guard_settle_body_sun(int n) {
    return '小怪偷走了 $n 阳光。';
  }

  @override
  String guard_settle_body_growth(int n) {
    return '$n 棵植物的成长被偷吃了一些。';
  }

  @override
  String guard_settle_body_win(int n) {
    return '你昨天打赢了小怪——已经帮你把 $n 阳光奖励收进账啦。';
  }

  @override
  String get guard_settle_foot => '今天记得回来守卫菜园哦！';

  @override
  String get guard_settle_ok => '知道了';

  @override
  String get guard_voucher_name_water => '浇水卡券';

  @override
  String get guard_voucher_name_labor => '劳动卡券';

  @override
  String get guard_voucher_name_fertilize => '施肥卡券';

  @override
  String get guard_voucher_name_free_water => '免费浇水卡券';

  @override
  String get guard_voucher_name_free_fertilize => '免费施肥卡券';

  @override
  String get guard_voucher_desc_water => '今日浇水每次可减少 1 阳光消耗';

  @override
  String get guard_voucher_desc_labor => '今日除草除虫每次可多赚 1 阳光';

  @override
  String get guard_voucher_desc_fertilize => '今日施肥每次可减少 2 阳光消耗';

  @override
  String get guard_voucher_desc_free_water => '今日第 1 次浇水完全免费';

  @override
  String get guard_voucher_desc_free_fertilize => '今日第 1 次施肥完全免费';

  @override
  String get guard_voucher_name_free_water_3 => '免费浇水卡券（3 次）';

  @override
  String get guard_voucher_name_free_fertilize_2 => '免费施肥卡券（2 次）';

  @override
  String get guard_voucher_desc_free_water_3 => '今日前 3 次浇水完全免费';

  @override
  String get guard_voucher_desc_free_fertilize_2 => '今日前 2 次施肥完全免费';

  @override
  String get guard_voucher_name_focus_meal => '专注加餐卡券';

  @override
  String get guard_voucher_name_focus_boost => '专注放大卡券';

  @override
  String get guard_voucher_desc_focus_meal => '今日累计专注满 15 分钟，额外获得 10 阳光';

  @override
  String get guard_voucher_desc_focus_boost => '今日每场专注结算的阳光额外加 20%';

  @override
  String get guard_intro_locked => '还没遇到过';

  @override
  String get guard_intro_desc_sunrat => '凑到阳光边上把阳光偷走，不会碰菜——跑得慢，先拿它练手。';

  @override
  String get guard_intro_desc_leafbug => '趴在植物上，会偷偷吃掉植物的成长进度，让菜长得变慢。';

  @override
  String get guard_intro_desc_sneakthief => '阳光和植物的成长进度它都偷，最贪心——看到它要优先赶走！';

  @override
  String guard_confirm_pay_title(int cost) {
    return '要花费 $cost 阳光，\n进行花园守卫吗？';
  }

  @override
  String get guard_confirm_pay_later => '今天不赶了';

  @override
  String get guard_confirm_free_title => '要派出向日葵战士，\n进行花园守卫吗？';

  @override
  String get guard_voucher_short_water => '浇水';

  @override
  String get guard_voucher_short_labor => '除草';

  @override
  String get guard_voucher_short_fertilize => '施肥';

  @override
  String get guard_voucher_short_free_water => '免费浇水';

  @override
  String get guard_voucher_short_free_fertilize => '免费施肥';

  @override
  String get guard_voucher_short_free_water_3 => '免费浇水3次';

  @override
  String get guard_voucher_short_free_fertilize_2 => '免费施肥2次';

  @override
  String get guard_voucher_short_focus => '专注';

  @override
  String guard_chip_inline_prefix(String action) {
    return '今日$action';
  }

  @override
  String guard_stolen_today(int n) {
    return '昨晚被偷走了 $n 点成长';
  }

  @override
  String get guard_result_premium_hint => '开通完整版后，守卫胜利还会掉落高级宝箱，奖励更丰富哦！';

  @override
  String get guard_result_collect => '收下';

  @override
  String get wishTreeTitle => '我的许愿树';

  @override
  String get wishPageTitle => '美好愿望';

  @override
  String get wishSceneBoxLabel => '收藏箱';

  @override
  String get wishScenePoolLabel => '愿望池';

  @override
  String get wishBoxListHint => '暂时没能实现的愿望可以先放在收藏箱里，以后再拿出来实现';

  @override
  String get wishPoolListHint => '这里放着已经实现的愿望，点开看看它们是怎么做到的';

  @override
  String get wishHelpRule1 => '点「开始许愿」写下愿望，它会变成一颗蛋挂在树上';

  @override
  String get wishHelpRule2 => '给愿望想办法、坚持打卡，蛋就会慢慢长大';

  @override
  String get wishHelpRule3 => '随着专注等级提升，会解锁更多愿望栏';

  @override
  String get wishHelpRule4 => '实现的愿望会搬进愿望池，暂时不做的先收进收藏箱';

  @override
  String get gardenWishTreeEntryLabel => '许愿树';

  @override
  String wishTreeHanging(int mounted, int quota) {
    return '已挂 $mounted / 额度 $quota';
  }

  @override
  String wishTreeLevel(int level) {
    return 'Lv.$level';
  }

  @override
  String get wishTreeStart => '开始许愿';

  @override
  String get wishTreeSoftGateHint => '先在花园里种下一株植物，就能开始许愿啦';

  @override
  String get wishTreeSlotFullHint => '树上已经挂满啦，继续专注升级就能挂更多';

  @override
  String get wishTreeGuideTitle => '许愿树小贴士';

  @override
  String get wishTreeGuideOk => '知道啦';

  @override
  String get wishTreeTabTree => '树上';

  @override
  String wishTreeTabBox(int count) {
    return '收藏箱 $count';
  }

  @override
  String wishTreeTabPool(int count) {
    return '达成所愿池 $count';
  }

  @override
  String get wishTreeEmptyTree => '树上还没有愿望，点「开始许愿」写下第一个吧';

  @override
  String get wishTreeEmptyBox => '愿望收藏箱还是空的';

  @override
  String get wishTreeEmptyPool => '还没有达成的愿望，继续加油哦';

  @override
  String wishTreeWishDate(String date) {
    return '许愿日期 $date';
  }

  @override
  String wishTreeFulfillDate(String date) {
    return '实现日期 $date';
  }

  @override
  String wishTreePoolDateRange(String wishDate, String fulfilledDate) {
    return '$wishDate 许的愿望 · $fulfilledDate 实现';
  }

  @override
  String wishTreeWaitDays(int days) {
    return '等了 $days 天';
  }

  @override
  String wishTreeTaskBadge(int count) {
    return '小办法 $count 个';
  }

  @override
  String get wishWayLabel => '小办法';

  @override
  String get wishWayTitle => '你的愿望可以通过这些小办法实现哦';

  @override
  String get wishGoGrowthHint => '去成长里面实现你的愿望吧';

  @override
  String wishWayCountBadge(int count) {
    return '小办法 $count 个';
  }

  @override
  String get wishStateHangingHint => '想让爸爸妈妈帮帮忙？让他们看看你的愿望吧';

  @override
  String get wishStateParentWorking => '爸爸妈妈正在帮你想办法实现愿望……';

  @override
  String get wishTreeStaleHint => '有点久了';

  @override
  String get wishTreeReplyEmpty => '爸爸妈妈还没回信';

  @override
  String get wishTreeTagRibbon => '暂时做不到';

  @override
  String get wishTreeChangeWish => '换一个愿望';

  @override
  String get wishDetailChangeWishShort => '换个愿望';

  @override
  String get wishDetailCollectShort => '放进收藏箱';

  @override
  String get wishDetailPutInPool => '放进愿望池';

  @override
  String get wishTreeSelfFulfillConfirm => '确定是你自己做到的吗？';

  @override
  String get wishTreeBoxFullHint => '树上已经挂满啦，先实现一个再取回';

  @override
  String wishTreeMilestone(int count) {
    return '已盖 $count 枚章';
  }

  @override
  String get wishTaskBadgeLabel => '愿望任务';

  @override
  String wishTaskBadgeOfWish(String wishTitle) {
    return '愿望任务 · $wishTitle';
  }

  @override
  String wishProgressFocusMinutes(int doneMinutes, int leftMinutes) {
    return '已专注 $doneMinutes 分钟，还差 $leftMinutes 分钟';
  }

  @override
  String wishProgressTaskCount(int doneCount, int leftCount) {
    return '已完成 $doneCount 个小办法，还差 $leftCount 个';
  }

  @override
  String get wishFruitGrowing => '愿望的果实正在成长';

  @override
  String get wishFruitWaiting => '等待开始';

  @override
  String get wishNoTargetYet => '等爸爸妈妈设定目标';

  @override
  String get wishCollectToBox => '放进愿望收藏箱';

  @override
  String get wishRestoreFromBox => '取回';

  @override
  String get wishSelfFulfill => '我做到了';

  @override
  String get wishDetailRealized => '实现了';

  @override
  String get wishRealizedCongrats => '恭喜，愿望实现啦！';

  @override
  String get wishSelfFulfillConfirm => '确定是你自己做到的吗？';

  @override
  String get wishSelfFulfilledBadge => '我自己做到的';

  @override
  String get wishParentFulfilledBadge => '爸爸妈妈帮我做到的';

  @override
  String get wishNoticeReplyTitle => '爸爸妈妈回应你啦';

  @override
  String get wishNoticeTaskVerified => '爸爸妈妈确认你做到啦';

  @override
  String get wishNoticeTaskRejected => '爸爸妈妈说这个再试试';

  @override
  String get wishBoxFullHint => '树上已经挂满啦，先实现一个再取回';

  @override
  String get wishStaleHint => '有点久了';

  @override
  String get wishPlanTogetherHint => '和孩子一起商量着填';

  @override
  String get wishAnnivTitle => '历史上的今天';

  @override
  String wishAnnivYearsAgo(int years) {
    return '这是你$years年前的今天许的';
  }

  @override
  String get wishAnnivLastYear => '这是你去年今天许的';

  @override
  String get wishAnnivFulfilled => '后来它实现了';

  @override
  String get wishAnnivOnTree => '它还在树上等你';

  @override
  String get wishAnnivBoxed => '它被收进了愿望收藏箱';

  @override
  String get wishAnnivChanged => '你后来换成了别的愿望';

  @override
  String wishAnnivMore(int count) {
    return '还有 $count 条';
  }

  @override
  String get wishAnnivLook => '看看它';

  @override
  String get wishAnnivDismiss => '收起';

  @override
  String get wishAnnivGone => '这个愿望已经不在啦';

  @override
  String get wishComposeTitle => '许个愿吧';

  @override
  String get wishComposeHint => '把你想要的愿望写下来';

  @override
  String wishComposeCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String get wishComposeTooLong => '字太多啦，删掉一些吧';

  @override
  String get wishComposeSubmit => '挂到树上';

  @override
  String get wishComposeSaveFailed => '没挂上，草稿帮你留着啦';

  @override
  String get wishTaskGoFocus => '去专注';

  @override
  String get wishTaskDidIt => '我做到了';

  @override
  String get wishTaskDone => '已完成';

  @override
  String get wishTaskPending => '等家长确认';

  @override
  String get wishTaskSubmitConfirm => '提交后等爸爸妈妈确认，通过后愿望就实现啦';

  @override
  String parentWishTaskBuyGift(String wishText) {
    return '确认后愿望将实现 · 请给小朋友买：$wishText';
  }

  @override
  String get wishCategoryOther => '其他';

  @override
  String get wishCategoryGift => '礼物';

  @override
  String get wishCategoryExperience => '一次体验';

  @override
  String get wishCategoryToy => '玩具';

  @override
  String get wishCategoryGrowth => '成长';

  @override
  String get wishCategoryCompanionship => '陪伴';

  @override
  String get shared_wish_tag_need_more_time => '需要更多时间';

  @override
  String get shared_wish_tag_over_budget => '超出预算';

  @override
  String get shared_wish_tag_not_possible => '现实里做不到';

  @override
  String get shared_wish_tag_smaller_wish => '换一个更小的愿望';

  @override
  String get shared_wish_tag_wait_for_moment => '等一个特别的时机';

  @override
  String get shared_wish_tag_parents_working_on_it => '爸爸妈妈也在想办法';

  @override
  String get shared_wish_reply_hard_but_love =>
      '这个愿望有点难做到，不过爸爸妈妈记在心里了，我们一起想想别的办法，好吗？';

  @override
  String get shared_wish_reply_dinosaur =>
      '养恐龙这件事爸爸妈妈真的做不到，但你想要的那种勇敢，我们一定帮你实现。';

  @override
  String get shared_wish_reply_wait_and_see => '现在还不行，我们再等一等，等你再长大一点，也许就可以啦。';

  @override
  String get shared_wish_reply_too_expensive => '这个要花好多钱，爸爸妈妈想和你商量一个我们都能接受的办法。';

  @override
  String get shared_wish_reply_smaller_wish => '我们可以把它换成一个小一点、但一样开心的愿望，你愿意吗？';

  @override
  String get shared_wish_reply_we_saw_it => '你的愿望爸爸妈妈看到了，写下来就已经很棒了。';

  @override
  String shared_wish_reply_on_occasion(String occasion) {
    return '等 $occasion 那天，爸爸妈妈会认真准备这个礼物。';
  }

  @override
  String get shared_wish_reply_we_want_it_too => '爸爸妈妈也想做到，我们一起努力攒一攒，好不好？';

  @override
  String get shared_wish_occasion_birthday => '生日';

  @override
  String get shared_wish_occasion_new_year => '新年';

  @override
  String get shared_wish_occasion_christmas => '圣诞节';

  @override
  String get shared_wish_occasion_end_of_term => '期末';

  @override
  String get shared_wish_occasion_trip_day => '旅行出发日';

  @override
  String get parent_wish_tree_title => '孩子的许愿树';

  @override
  String get parent_wish_section_verify => '待我核销';

  @override
  String get parent_wish_section_setup => '待我安排';

  @override
  String get parent_wish_section_progress => '进行中';

  @override
  String parent_wish_view_all(int count) {
    return '查看全部 $count 条';
  }

  @override
  String get parent_wish_self_fulfilled_title => '✨ 孩子说做到了';

  @override
  String get parent_wish_action_setup => '设定目标 + 布置任务';

  @override
  String get parent_wish_action_fulfill => '直接实现';

  @override
  String get parent_wish_action_tag => '贴标签 + 温柔回复';

  @override
  String get parent_wish_undo => '退回树上';

  @override
  String get parent_wish_undo_confirm => '确定要把这个愿望退回树上吗？';

  @override
  String get parent_wish_fulfill_confirm => '确定现在就实现这个愿望吗？';

  @override
  String get parent_wish_empty => '暂时没有需要处理的愿望';

  @override
  String get parent_wish_editor_title => '设定目标 + 布置任务';

  @override
  String get parent_wish_tab_goal => '目标';

  @override
  String get parent_wish_tab_tasks => '任务';

  @override
  String get parent_wish_goal_mode_label => '目标口径';

  @override
  String get wishGoalFocusMinutes => '专注分钟';

  @override
  String get wishGoalTaskCount => '任务条数';

  @override
  String get parent_wish_goal_value_label => '目标值';

  @override
  String get parent_wish_goal_decrease_confirm => '调低目标会按已完成进度保底，确定调整吗？';

  @override
  String get parent_wish_goal_increase_confirm => '目标一次不能调太高，确定调整吗？';

  @override
  String get parent_wish_goal_upscale_reject => '请分几次调整';

  @override
  String get parent_wish_task_add => '添加任务';

  @override
  String parent_wish_task_max(int max) {
    return '最多 $max 个任务';
  }

  @override
  String get parent_wish_task_name => '任务名称';

  @override
  String get parent_wish_task_focus => '专注型任务';

  @override
  String get parent_wish_task_minutes => '单次专注（分钟）';

  @override
  String get parent_wish_task_remove_confirm => '删除任务会影响任务条数口径，确定删除吗？';

  @override
  String get parent_wish_focus_desc => '孩子专注达标后自动完成';

  @override
  String get parent_wish_manual_desc => '孩子点「我做到了」，等家长核销';

  @override
  String get parent_wish_sheet_title => '温柔回复';

  @override
  String get parent_wish_tag_hint => '选一个标签（可以跳过）';

  @override
  String get parent_wish_reply_preset => '预设回复';

  @override
  String get parent_wish_reply_input => '想对孩子说的话';

  @override
  String get parent_wish_occasion_hint => '选一个时机';

  @override
  String get parent_wish_tag_apply => '贴上标签';

  @override
  String get parent_wish_reply_apply => '发送回复';

  @override
  String get parent_wish_verify => '核销';

  @override
  String get parent_wish_reject => '驳回';

  @override
  String get premium_revoked_dialog_title => '权益已撤销';

  @override
  String get premium_revoked_dialog_body =>
      '该订单已全额退款，对应激活码已被吊销。为保护付费内容，本地权益票据将被清除，App 会回到免费档。如有疑问请查看购买页的退款说明。';

  @override
  String get premium_revoked_dialog_confirm => '我知道了';
}
