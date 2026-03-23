import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/core/widgets/shimmer_image.dart';
import 'package:balr_mobile_app/features/home/providers/level_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../bloc/sessions_bloc.dart';
import '../bloc/sessions_event.dart';
import '../bloc/sessions_state.dart';
import '../../data/repositories/sessions_repository_impl.dart';
import 'package:balr_mobile_app/core/widgets/new_badge.dart';
import 'session_detail_screen.dart';

class SessionsScreen extends StatelessWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SessionsBloc(
        repository: SessionsRepositoryImpl(),
      )..add(const LoadSessions()),
      child: const _SessionsScreenContent(),
    );
  }
}

class _SessionsScreenContent extends StatelessWidget {
  const _SessionsScreenContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: BlocBuilder<SessionsBloc, SessionsState>(
          builder: (context, state) {
            if (state is SessionsLoading) {
              return ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: 5,
                itemBuilder: (context, index) => const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: _SessionShimmerCard(),
                ),
              );
            }

            if (state is SessionsError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Error: ${state.message}',
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<SessionsBloc>().add(const LoadSessions());
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            if (state is SessionsLoaded) {
              // Filter sessions by level using LevelProvider
              final selectedLevel = context.watch<LevelProvider>().selectedLevel;
              final filteredSessions = state.sessions.where((session) {
                return session.level == selectedLevel;
              }).toList();

              if (filteredSessions.isEmpty) {
                return Center(
                  child: Text(
                    'No $selectedLevel sessions available',
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              }

              return RefreshIndicator(
                color: AppColors.goldMiddle,
                backgroundColor: Colors.black,
                onRefresh: () async {
                  context.read<SessionsBloc>().add(const RefreshSessions());
                  await context.read<SessionsBloc>().stream.firstWhere(
                    (s) => s is SessionsLoaded || s is SessionsError,
                  );
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                    const SliverAppBar(
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      floating: true,
                      snap: true,
                      centerTitle: false,
                      titleSpacing: 16,
                      title: Text(
                        'SESSIONS',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final session = filteredSessions[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _SessionCard(session: session),
                            );
                          },
                          childCount: filteredSessions.length,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final dynamic session;

  const _SessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final card = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 2.5 / 1, // Professional banner-like dimensions (less tall)
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'session_${session.uuid}',
              child: ShimmerImage(
                imagePath: session.image,
                fit: BoxFit.cover,
                borderRadius: 0,
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.05),
                      Colors.black.withOpacity(0.35),
                      Colors.black.withOpacity(0.55),
                    ],
                  ),
                ),
              ),
            ),
            // NEW badge (top-right)
            Positioned(
              top: 10,
              right: 10,
              child: NewBadge(createdAt: session.createdAt),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Text(
                session.name.toUpperCase(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return _InkWrapper(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SessionDetailScreen(sessionId: session.uuid),
          ),
        );
      },
      borderRadius: 16,
      child: card,
    );
  }
}

class _SessionShimmerCard extends StatelessWidget {
  const _SessionShimmerCard();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 2.5 / 1,
        child: Shimmer.fromColors(
          baseColor: const Color(0xFF1A1A1A),
          highlightColor: Colors.white.withValues(alpha: 0.1),
          period: const Duration(milliseconds: 1200),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(color: const Color(0xFF1A1A1A)),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 160,
                        height: 18,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 100,
                        height: 14,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InkWrapper extends StatelessWidget {
  const _InkWrapper({
    required this.child,
    required this.onTap,
    this.borderRadius = 12,
  });

  final Widget child;
  final double borderRadius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(0.02),
      borderRadius: BorderRadius.circular(borderRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.white.withOpacity(0.08),
        highlightColor: Colors.white.withOpacity(0.04),
        child: child,
      ),
    );
  }
}

