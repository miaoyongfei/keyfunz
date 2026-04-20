import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.go('/settings'),
        ),
        title: const Text(
          '帮助中心',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          _HelpCategoryCard(
            icon: Icons.menu_book,
            title: '新手入门',
            description: '如何创建角色、如何开始练习',
            onTap: () => _showHelpDetail(context, '新手入门', _noviceGuideContent),
          ),
          const SizedBox(height: AppSpacing.md),
          _HelpCategoryCard(
            icon: Icons.school,
            title: '模块介绍',
            description: '各模块功能和练习方法',
            onTap: () => _showHelpDetail(context, '模块介绍', _moduleGuideContent),
          ),
          const SizedBox(height: AppSpacing.md),
          _HelpCategoryCard(
            icon: Icons.diamond,
            title: '积分与徽章',
            description: '积分获取、徽章解锁',
            onTap: () => _showHelpDetail(context, '积分与徽章', _pointsGuideContent),
          ),
          const SizedBox(height: AppSpacing.md),
          _HelpCategoryCard(
            icon: Icons.help_outline,
            title: '常见问题',
            description: '卡关、签到、备份等问题解答',
            onTap: () => _showHelpDetail(context, '常见问题', _faqContent),
          ),
        ],
      ),
    );
  }

  static const List<Map<String, String>> _noviceGuideContent = [
    {'title': '如何创建角色？', 'content': '登录后，点击首页的"创建角色"按钮，输入角色名称（最多15个字符），选择你喜欢头像，即可创建第一个角色。一个账号最多可以创建5个角色。'},
    {'title': '如何开始练习？', 'content': '创建角色后，在首页可以看到所有练习模块：入门、英语单词、拼音、古诗词、英语美文。点击任意模块即可开始练习。'},
    {'title': '入门模块是什么？', 'content': '入门模块专门为零基础用户设计，帮你熟悉键盘位置。每关练习2个对称的字母键，如F和J。完成入门练习后，你的打字基础会更扎实！'},
    {'title': '什么是游戏关卡？', 'content': '在学习模块中，每3关会插入一个游戏关卡（🎮标识）。目前有两种游戏：青蛙过河和射击游戏。游戏可以跳过，但完成游戏会获得额外积分奖励。'},
  ];

  static const List<Map<String, String>> _moduleGuideContent = [
    {'title': '入门模块', 'content': '12个关卡，练习键盘基础。每个关卡2个字母键，左右手交替练习。完成入门后，你将熟悉键盘布局。'},
    {'title': '英语单词模块', 'content': '包含小学三年级到初中三年级的必备词汇，共63个关卡。按年级分组，每个关卡随机出现该年级的词汇。'},
    {'title': '拼音模块', 'content': '50个关卡，包含所有声母和韵母的练习。每关5个拼音字母，先练声母后练韵母，帮你巩固中文输入基础。'},
    {'title': '古诗词模块', 'content': '75首小学和初中必备古诗词。关卡按诗词长度从短到长排列，每首诗词为一个关卡。'},
    {'title': '英语美文模块', 'content': '50篇经典英语美文，每篇约100个单词。每个关卡练习一篇美文，帮助你提升英语阅读和打字能力。'},
    {'title': '游戏模块', 'content': '青蛙过河和射击游戏两种。可以在设置中调整游戏难度：简单（每词10秒）、困难（7秒）、地狱（3秒）。'},
  ];

  static const List<Map<String, String>> _pointsGuideContent = [
    {'title': '如何获得积分？', 'content': '首次通关任意关卡可获得积分：入门50分，英语单词100-220分（按长度），拼音80分，英语美文200分，古诗词150分。\n\n额外奖励：\n• 突破个人纪录：+10分\n• 满分通关(100分)：+20分\n• 零失误(100%准确率)：+10分\n• 一击通关：+100分\n• 连胜激励(连续3关)：+50分'},
    {'title': '重复挑战有积分吗？', 'content': '有的！第2次及以上通关可获得10%基础积分。虽然比首次少，但坚持练习也能积少成多。'},
    {'title': '积分有什么用？', 'content': '积分可以在徽章商店兑换各种主题徽章！徽章不仅是荣誉象征，部分徽章还带有特殊称号，显示在你的角色资料上。'},
    {'title': '如何解锁徽章？', 'content': '在徽章页面查看所有可兑换的徽章。点击未解锁的徽章，如果积分足够即可兑换。徽章按稀有度分类：普通、优秀、稀有、史诗、传奇、神话。'},
  ];

  static const List<Map<String, String>> _faqContent = [
    {'title': '卡关了怎么办？', 'content': '如果同一关卡失败3次，系统会提供打字技巧提示。你也可以选择"降低难度"选项，下一关的通关分数要求会降低10分。或者休息一下，明天再挑战！'},
    {'title': '可以跳过游戏关卡吗？', 'content': '可以的！游戏关卡右上角有"跳过游戏"按钮。跳过不扣分，但也不会获得游戏积分奖励。跳过后视为完成当前进度节点，可以继续下一打字关卡。'},
    {'title': '签到规则是什么？', 'content': '每日签到可获得积分奖励。本周连续签到天数越多，当日奖励越高。周末签到还有额外50%加成！注意：签到不能补签，但本周累计积分不会因断签而清零。'},
    {'title': '如何备份数据？', 'content': '目前版本数据存储在本地设备。如果需要备份，建议定期截屏保存你的角色数据和徽章收集进度。后续版本会支持数据导出功能。'},
    {'title': '如何切换主题？', 'content': '在设置页面点击"主题切换"，可以选择6种不同风格的主题：趣味学习、NBA篮球、音乐明星、电影明星、古风、小猪佩奇。'},
    {'title': '忘记密码怎么办？', 'content': '由于是本地单机应用，密码无法找回。请在注册时设置易于记忆的密码，或将密码记录在安全的地方。'},
  ];

  void _showHelpDetail(BuildContext context, String title, List<Map<String, String>> content) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _HelpDetailScreen(title: title, content: content),
      ),
    );
  }
}

class _HelpCategoryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _HelpCategoryCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.white.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpDetailScreen extends StatelessWidget {
  final String title;
  final List<Map<String, String>> content;

  const _HelpDetailScreen({
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: content.length,
        itemBuilder: (context, index) {
          final item = content[index];
          return Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title']!,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  item['content']!,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
