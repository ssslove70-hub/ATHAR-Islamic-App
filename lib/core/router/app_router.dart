import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/account/presentation/account_screen.dart';
import '../../features/review/presentation/review_screen.dart';
import '../../features/adhkar/presentation/adhkar_screens.dart';
import '../../features/assistant/presentation/assistant_screen.dart';
import '../../features/clock/presentation/calendar_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/memorization/presentation/memorization_screen.dart';
import '../../features/more/presentation/more_screens.dart';
import '../../features/prayer/presentation/prayer_screen.dart';
import '../../features/prayer/presentation/prayer_settings_screen.dart';
import '../../features/qibla/presentation/qibla_screens.dart';
import '../../features/quran/presentation/quran_screen.dart';
import '../../features/quran/presentation/surah_reader_screen.dart';
import '../../features/fiqh/presentation/fiqh_screens.dart';
import '../../features/library/presentation/library_registry_screen.dart';
import '../../features/library/presentation/library_search_screen.dart';
import '../../features/research_search/presentation/research_search_screen.dart';
import '../../features/isnad/presentation/isnad_import_screen.dart';
import '../../features/isnad/presentation/isnad_editors.dart';
import '../../features/isnad/presentation/isnad_screens.dart';
import '../../features/sciences/presentation/sciences_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import 'app_routes.dart';
import 'app_shell.dart';

export 'app_routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SplashScreen()),
      ),
      StatefulShellRoute(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        navigatorContainerBuilder: (context, shell, children) =>
            FadingBranchContainer(
              currentIndex: shell.currentIndex,
              children: children,
            ),
        branches: [
          _branch(AppRoutes.home, (_) => const HomeScreen()),
          _branch(AppRoutes.quran, (_) => const QuranScreen(), [
            GoRoute(
              path: 'surah/:n',
              pageBuilder: (context, state) => _page(
                state,
                SurahReaderScreen(
                  surah: int.tryParse(state.pathParameters['n']!) ?? 0,
                  initialAyah: int.tryParse(
                    state.uri.queryParameters['ayah'] ?? '',
                  ),
                ),
              ),
            ),
          ]),
          _branch(AppRoutes.memorization, (_) => const MemorizationScreen(), [
            GoRoute(
              path: 'tool/:id',
              pageBuilder: (context, state) => _page(
                state,
                MemorizationToolScreen(toolId: state.pathParameters['id']!),
              ),
            ),
          ]),
          _branch(AppRoutes.sciences, (_) => const SciencesScreen(), [
            GoRoute(
              path: 'research-search',
              pageBuilder: (context, state) =>
                  _page(state, const ResearchSearchScreen()),
            ),
            GoRoute(
              path: 'library',
              pageBuilder: (context, state) => _page(
                state,
                LibrarySearchScreen(
                  initialQuery: state.uri.queryParameters['q'] ?? '',
                ),
              ),
              routes: [
                GoRoute(
                  path: 'registry',
                  pageBuilder: (context, state) =>
                      _page(state, const LibraryRegistryScreen()),
                ),
              ],
            ),
            GoRoute(
              path: 'isnad',
              pageBuilder: (context, state) =>
                  _page(state, const IsnadHomeScreen()),
              routes: [
                GoRoute(
                  path: 'new/hadith',
                  pageBuilder: (context, state) =>
                      _page(state, const HadithEditorScreen()),
                ),
                GoRoute(
                  path: 'new/narrator',
                  pageBuilder: (context, state) =>
                      _page(state, const NarratorEditorScreen()),
                ),
                GoRoute(
                  path: 'new/source',
                  pageBuilder: (context, state) =>
                      _page(state, const SourceEditorScreen()),
                ),
                GoRoute(
                  path: 'import',
                  pageBuilder: (context, state) =>
                      _page(state, const IsnadImportScreen()),
                ),
                GoRoute(
                  path: 'narrator/:id',
                  pageBuilder: (context, state) => _page(
                    state,
                    NarratorScreen(narratorId: state.pathParameters['id']!),
                  ),
                ),
                GoRoute(
                  path: 'hadith/:id',
                  pageBuilder: (context, state) => _page(
                    state,
                    HadithScreen(hadithId: state.pathParameters['id']!),
                  ),
                  routes: [
                    GoRoute(
                      path: 'add-isnad',
                      pageBuilder: (context, state) => _page(
                        state,
                        IsnadEditorScreen(
                          hadithId: state.pathParameters['id']!,
                        ),
                      ),
                    ),
                    GoRoute(
                      path: 'add-madar',
                      pageBuilder: (context, state) => _page(
                        state,
                        MadarEditorScreen(
                          hadithId: state.pathParameters['id']!,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            GoRoute(
              path: 'fiqh',
              pageBuilder: (context, state) =>
                  _page(state, const FiqhHomeScreen()),
              routes: [
                GoRoute(
                  path: 'new',
                  pageBuilder: (context, state) =>
                      _page(state, const FiqhIssueEditorScreen()),
                ),
                GoRoute(
                  path: 'issue/:id',
                  pageBuilder: (context, state) => _page(
                    state,
                    FiqhIssueScreen(issueId: state.pathParameters['id']!),
                  ),
                  routes: [
                    GoRoute(
                      path: 'edit',
                      pageBuilder: (context, state) => _page(
                        state,
                        FiqhIssueEditorScreen(
                          issueId: state.pathParameters['id']!,
                        ),
                      ),
                    ),
                    GoRoute(
                      path: 'compare',
                      pageBuilder: (context, state) => _page(
                        state,
                        FiqhCompareScreen(issueId: state.pathParameters['id']!),
                      ),
                    ),
                    GoRoute(
                      path: 'add-position',
                      pageBuilder: (context, state) => _page(
                        state,
                        FiqhPositionEditorScreen(
                          issueId: state.pathParameters['id']!,
                        ),
                      ),
                    ),
                    GoRoute(
                      path: 'add-evidence',
                      pageBuilder: (context, state) => _page(
                        state,
                        FiqhEvidenceEditorScreen(
                          issueId: state.pathParameters['id']!,
                          positionId: state.uri.queryParameters['position'],
                        ),
                      ),
                    ),
                    GoRoute(
                      path: 'add-note',
                      pageBuilder: (context, state) => _page(
                        state,
                        FiqhNoteEditorScreen(
                          issueId: state.pathParameters['id']!,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            GoRoute(
              path: 'section/:id',
              pageBuilder: (context, state) => _page(
                state,
                ScienceSectionScreen(sectionId: state.pathParameters['id']!),
              ),
            ),
          ]),
          _branch(AppRoutes.assistant, (_) => const AssistantScreen()),
        ],
      ),
      _route(AppRoutes.settings, (_) => const SettingsScreen()),
      _route(AppRoutes.more, (_) => const MoreScreen()),
      GoRoute(
        path: AppRoutes.prayer,
        pageBuilder: (context, state) => _page(state, const PrayerScreen()),
        routes: [
          GoRoute(
            path: 'settings',
            pageBuilder: (context, state) =>
                _page(state, const PrayerSettingsScreen()),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.adhkar,
        pageBuilder: (context, state) => _page(state, const AdhkarScreen()),
        routes: [
          GoRoute(
            path: ':id',
            pageBuilder: (context, state) => _page(
              state,
              AdhkarCategoryScreen(categoryId: state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      _route(AppRoutes.qibla, (_) => const QiblaScreen()),
      _route(AppRoutes.compass, (_) => const CompassScreen()),
      _route(AppRoutes.calendar, (_) => const CalendarScreen()),
      _route(AppRoutes.myLibrary, (_) => const MyLibraryScreen()),
      _route(AppRoutes.journeys, (_) => const JourneysScreen()),
      _route(AppRoutes.about, (_) => const AboutScreen()),
      _route(AppRoutes.privacy, (_) => const PrivacyScreen()),
      _route(AppRoutes.account, (_) => const AccountScreen()),
      _route(AppRoutes.review, (_) => const ReviewScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellBranch _branch(
  String path,
  Widget Function(GoRouterState) screen, [
  List<RouteBase> routes = const [],
]) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      pageBuilder: (context, state) => NoTransitionPage(child: screen(state)),
      routes: routes,
    ),
  ],
);

GoRoute _route(String path, Widget Function(GoRouterState) screen) => GoRoute(
  path: path,
  pageBuilder: (context, state) => _page(state, screen(state)),
);

/// انتقال الصفحات: تلاشٍ مع انزلاق خفيف، ويُلغى عند تقليل الحركة.
Page<void> _page(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      transitionsBuilder: (context, animation, secondary, child) {
        if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
