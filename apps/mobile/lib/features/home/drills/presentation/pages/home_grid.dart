import 'package:balr_mobile_app/core/widgets/shimmer_image.dart';
import 'package:balr_mobile_app/core/constants/app_colors.dart';
import './drills_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';
import '../bloc/home_grid_bloc.dart';
import '../bloc/home_grid_event.dart';
import '../bloc/home_grid_state.dart';

class HomeGrid extends StatelessWidget {
  const HomeGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeGridBloc()..add(const HomeGridLoadCategories()),
      child: const _HomeGridScaffold(),
    );
  }
}

class _HomeGridScaffold extends StatelessWidget {
  const _HomeGridScaffold();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
          child: BlocBuilder<HomeGridBloc, HomeGridState>(
            builder: (context, state) {
              if (state.isLoading) {
                return CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                    SliverAppBar(
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      floating: true,
                      snap: true,
                      centerTitle: false,
                      titleSpacing: 16,
                      title: const Text(
                        'DRILLS',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                      actions: const [SizedBox(width: 8)],
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: Text(
                          'Pick a category to explore related drills',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.all(16),
                      sliver: SliverGrid(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.78,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => const _CategoryShimmerCard(),
                          childCount: 6, // Show 6 shimmer cards
                        ),
                      ),
                    ),
                  ],
                );
              }
              if (state.isFailure) {
                return _ErrorView(message: state.errorMessage);
              }

              final categories =
                  state.categories; // يتوقع عناصر بها id/title/image

              return RefreshIndicator(
                color: AppColors.goldMiddle,
                backgroundColor: Colors.black,
                onRefresh: () async {
                  final bloc = context.read<HomeGridBloc>();
                  bloc.add(const HomeGridLoadCategories());

                  // Wait for loading to complete
                  await bloc.stream.firstWhere(
                    (state) => !state.isLoading,
                  );
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                  SliverAppBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    floating: true,
                    snap: true,
                    centerTitle: false,
                    titleSpacing: 16,
                    title: const Text(
                      'DRILLS',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                    actions: const [SizedBox(width: 8)],
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Text(
                        'Pick a category to explore related drills',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),

                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: 0.78,
                          ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final category = categories[index];
                        final id = category['id'] ?? '';
                        final title = category['title'] ?? '';
                        final imagePath = category['image'] ?? '';

                        return _CategoryCard(
                          title: title,
                          imagePath: imagePath,
                          onTap: () {
                            // نمرّر الـ Id والعنوان فقط
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                transitionDuration: const Duration(
                                  milliseconds: 300,
                                ),
                                pageBuilder:
                                    (_, __, ___) => DrillsListScreen(
                                      mainId: id,
                                      categoryTitle: title,
                                    ),
                                transitionsBuilder: (_, anim, __, child) {
                                  final curved = CurvedAnimation(
                                    parent: anim,
                                    curve: Curves.easeOutCubic,
                                  );
                                  return FadeTransition(
                                    opacity: curved,
                                    child: child,
                                  );
                                },
                              ),
                            );
                          },
                        );
                      }, childCount: categories.length),
                    ),
                  ),
                ],
              ),
              );
            },
          ),
        ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.title,
    required this.imagePath,
    required this.onTap,
  });

  final String title;
  final String imagePath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final card = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // الصورة (ShimmerImage يدعم network/asset إذا عدّلته كما اقترحنا)
          Hero(
            tag: 'catimg_$title',
            child: ShimmerImage(
              imagePath: imagePath,
              fit: BoxFit.cover,
              borderRadius: 0,
            ),
          ),

          // تعتيم متدرّج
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

          // المحتوى
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [],
            ),
          ),

          // العنوان أسفل
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Text(
              title.toUpperCase(),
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
    );

    return _InkWrapper(onTap: onTap, borderRadius: 16, child: card);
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

class _ErrorView extends StatelessWidget {
  const _ErrorView({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.white70, size: 36),
            const SizedBox(height: 12),
            Text(
              message ?? 'Failed to load categories',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                context.read<HomeGridBloc>().add(
                  const HomeGridLoadCategories(),
                );
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

// Shimmer skeleton for category cards
class _CategoryShimmerCard extends StatelessWidget {
  const _CategoryShimmerCard();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Shimmer.fromColors(
        baseColor: const Color(0xFF1A1A1A),
        highlightColor: Colors.white.withOpacity(0.1),
        period: const Duration(milliseconds: 1200),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background
              Container(
                color: const Color(0xFF1A1A1A),
              ),
              // Gradient overlay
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
              // Title shimmer at bottom
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Container(
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
