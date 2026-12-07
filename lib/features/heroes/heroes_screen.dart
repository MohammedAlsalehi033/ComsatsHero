import 'package:flutter/material.dart';
import '../../core/theme/app_icons.dart';

import '../../core/theme/motion.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/common.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import '../shell/home_shell.dart';

class HeroesScreen extends StatefulWidget {
  const HeroesScreen({super.key});

  @override
  State<HeroesScreen> createState() => _HeroesScreenState();
}

class _HeroesScreenState extends State<HeroesScreen> {
  late final Stream<List<LeaderboardEntry>> _top = context.services.leaderboard.top();
  Future<int>? _myPosition;

  @override
  void initState() {
    super.initState();
    final me = context.services.auth.currentUser;
    if (me != null) _myPosition = context.services.leaderboard.positionOf(me);
  }

  @override
  Widget build(BuildContext context) {
    final me = context.services.auth.currentUser;
    return SafeArea(
      bottom: false,
      child: StreamBuilder<List<LeaderboardEntry>>(
        stream: _top,
        builder: (context, snap) {
          final list = snap.data;
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpace.page, 16, AppSpace.page, 32),
            children: [
              Text('Heroes', style: AppText.headline),
              const SizedBox(height: 18),
              if (me != null) EntranceAnimation(index: 0, child: _MyHeroCard(user: me, position: _myPosition)),
              if (snap.hasError)
                const EmptyState(
                    icon: AppIcons.wifiSlash, title: 'Couldn’t load heroes', message: 'Check your connection.')
              else if (list == null) ...[
                const SizedBox(height: 24),
                const Skeleton(height: 200),
                const SizedBox(height: 16),
                const SkeletonList(count: 4, itemHeight: 64),
              ] else if (list.isEmpty)
                const EmptyState(
                  icon: AppIcons.trophy,
                  title: 'The podium is empty',
                  message: 'Upload a paper and you could be the first hero.',
                )
              else ...[
                const SectionLabel('Top heroes'),
                _Podium(entries: list.take(3).toList(), meId: me?.id),
                const SizedBox(height: 14),
                if (list.length > 3)
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children: [
                        for (var i = 3; i < list.length; i++)
                          EntranceAnimation(index: i - 2, child: _RankRow(entry: list[i], isMe: list[i].user.id == me?.id)),
                      ],
                    ),
                  ),
                const SectionLabel('Hero levels'),
                const _LevelsLegend(),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _MyHeroCard extends StatelessWidget {
  final AppUser user;
  final Future<int>? position;
  const _MyHeroCard({required this.user, required this.position});

  @override
  Widget build(BuildContext context) {
    final level = HeroLevel.of(user.saves);
    final toNext = level.next == null ? 0 : level.next! - user.saves;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppGradients.brand,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(user: user, size: 48, onBrand: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('You · ${level.name}', style: AppText.caption.copyWith(color: AppColors.white.withValues(alpha: 0.8))),
                    const SizedBox(height: 3),
                    Text('${user.saves} saves', style: AppText.title.copyWith(color: AppColors.white, fontSize: 22, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              FutureBuilder<int>(
                future: position,
                builder: (_, s) => Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Rank', style: AppText.caption.copyWith(color: AppColors.white.withValues(alpha: 0.8))),
                    const SizedBox(height: 3),
                    Text(s.hasData ? '#${s.data}' : '–', style: AppText.number.copyWith(color: AppColors.white)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: level.progress(user.saves)),
              duration: const Duration(milliseconds: 1100),
              curve: AppMotion.emphasized,
              builder: (_, v, __) => LinearProgressIndicator(
                value: v,
                minHeight: 8,
                backgroundColor: AppColors.white.withValues(alpha: 0.2),
                color: AppColors.yellow,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  level.next == null
                      ? 'Legend status. You’re carrying the batch!'
                      : '$toNext more save${toNext == 1 ? '' : 's'} to ${HeroLevel.of(level.next!).name}',
                  style: AppText.caption.copyWith(color: AppColors.white, fontWeight: FontWeight.w500),
                ),
              ),
              GestureDetector(
                onTap: () => HomeShell.of(context).openUpload(),
                child: Row(children: [
                  Text('Upload', style: AppText.label.copyWith(color: AppColors.white, fontSize: 13.5)),
                  const SizedBox(width: 4),
                  const AppIcon(AppIcons.plusCircle, color: AppColors.white, size: 18),
                ]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Podium extends StatelessWidget {
  final List<LeaderboardEntry> entries;
  final String? meId;
  const _Podium({required this.entries, required this.meId});

  @override
  Widget build(BuildContext context) {
    LeaderboardEntry? at(int i) => i < entries.length ? entries[i] : null;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: _PodiumSpot(entry: at(1), place: 2, height: 92)),
        const SizedBox(width: 10),
        Expanded(child: _PodiumSpot(entry: at(0), place: 1, height: 128)),
        const SizedBox(width: 10),
        Expanded(child: _PodiumSpot(entry: at(2), place: 3, height: 72)),
      ],
    );
  }
}

class _PodiumSpot extends StatelessWidget {
  final LeaderboardEntry? entry;
  final int place;
  final double height;
  const _PodiumSpot({required this.entry, required this.place, required this.height});

  @override
  Widget build(BuildContext context) {
    final e = entry;
    if (e == null) return const SizedBox();
    final first = place == 1;
    final ring = first ? AppColors.yellow : AppColors.gray300;
    return Column(
      children: [
        if (first)
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: AppColors.yellow, shape: BoxShape.circle),
            child: const AppIcon(AppIcons.crown, color: AppColors.ink, size: 18),
          )
        else
          const SizedBox(height: 30),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: ring, width: 3)),
          child: UserAvatar(user: e.user, size: first ? 60 : 50),
        ),
        const SizedBox(height: 6),
        Text(e.user.firstName, style: AppText.subtitle.copyWith(fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 700 + place * 120),
          curve: AppMotion.emphasized,
          builder: (_, v, child) => Container(
            height: height * v,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: first ? AppGradients.brand : null,
              color: first ? null : AppColors.white,
              border: first ? null : Border.all(color: AppColors.gray200),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
            ),
            child: v > 0.6 ? child : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('$place', style: AppText.number.copyWith(color: first ? AppColors.white : AppColors.ink)),
              const SizedBox(height: 2),
              Text('${e.user.saves} saves',
                  style: AppText.caption.copyWith(color: first ? AppColors.white.withValues(alpha: 0.85) : AppColors.gray600)),
            ],
          ),
        ),
      ],
    );
  }
}

class _RankRow extends StatelessWidget {
  final LeaderboardEntry entry;
  final bool isMe;
  const _RankRow({required this.entry, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final u = entry.user;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text('${entry.position}', style: AppText.subtitle.copyWith(color: AppColors.gray600), textAlign: TextAlign.center),
          ),
          const SizedBox(width: 10),
          UserAvatar(user: u, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isMe ? '${u.displayName} (you)' : u.displayName,
                    style: AppText.subtitle.copyWith(color: isMe ? AppColors.blue : AppColors.ink)),
                Text([HeroLevel.of(u.saves).name, if (u.programLabel != null) u.programLabel!].join(' · '),
                    style: AppText.caption),
              ],
            ),
          ),
          Text('${u.saves}', style: AppText.title),
          const SizedBox(width: 4),
          Text('saves', style: AppText.caption),
        ],
      ),
    );
  }
}

class _LevelsLegend extends StatelessWidget {
  const _LevelsLegend();

  @override
  Widget build(BuildContext context) {
    const icons = [AppIcons.plant, AppIcons.handshake, AppIcons.lightning, AppIcons.crown];
    return Row(
      children: [
        for (var i = 0; i < HeroLevel.levels.length; i++) ...[
          Expanded(
            child: AppCard(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
              child: Column(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: AppColors.blue, shape: BoxShape.circle),
                    child: AppIcon(icons[i], color: AppColors.white, size: 18),
                  ),
                  const SizedBox(height: 6),
                  Text(HeroLevel.levels[i].name, style: AppText.caption.copyWith(fontWeight: FontWeight.w500, color: AppColors.ink)),
                  Text('${HeroLevel.levels[i].min}+', style: AppText.caption),
                ],
              ),
            ),
          ),
          if (i < HeroLevel.levels.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }
}
