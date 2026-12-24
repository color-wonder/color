// Copyright 2024 The C.O.L.O.R. team. All rights reserved.
// Compass-aligned: GoRouter for declarative routing.
// ViewModels are created in route builders and passed to screens.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:color/utils/logical_day.dart';
import 'package:color/data/repositories/color_router.dart';
import 'package:color/ui/memory/view_models/memory_viewmodel.dart';
import 'package:color/ui/memory/widgets/memory_screen.dart';
import 'package:color/ui/character/widgets/character_config_screen.dart';
import 'package:color/ui/character/widgets/tavern_import_screen.dart';
import 'package:color/ui/character/view_models/character_viewmodel.dart';
import 'package:color/ui/character/view_models/character_edit_viewmodel.dart';
import 'package:color/ui/character/view_models/friends_hub_viewmodel.dart';
import 'package:color/ui/character/view_models/persona_chat_viewmodel.dart';
import 'package:color/ui/character/widgets/friends_hub_screen.dart';
import 'package:color/ui/character/widgets/persona_chat_screen.dart';
import 'package:color/ui/calendar/view_models/calendar_viewmodel.dart';
import 'package:color/ui/calendar/widgets/calendar_screen.dart';
import 'package:color/ui/chat/view_models/chat_viewmodel.dart';
import 'package:color/ui/chat/widgets/chat_history_screen.dart';
import 'package:color/ui/timeline/widgets/timeline_card_detail_screen.dart';
import 'package:color/ui/settings/widgets/personal_center_screen.dart';
import 'package:color/ui/user_setup/widgets/user_setup_screen.dart';
import 'package:color/routing/routes.dart';
import 'package:color/domain/models/character_model.dart';

/// Creates the app [GoRouter]. Root content is built by [rootBuilder].
GoRouter createAppRouter(
  GlobalKey<NavigatorState> navigatorKey,
  Widget Function() rootBuilder,
) {
  return GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (_, __) => rootBuilder(),
      ),
      GoRoute(
        path: AppRoutes.userSetup,
        builder: (context, state) => UserSetupScreen(
          onUserCreated: () {
            context.go(AppRoutes.home);
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.memory,
        builder: (context, state) {
          final vm = MemoryViewModel(router: context.read<ColorRouter>());
          vm.loadMemory();
          return MemoryScreen(viewModel: vm);
        },
      ),
      GoRoute(
        path: AppRoutes.characterConfig,
        builder: (context, state) {
          final vm = CharacterViewModel(router: context.read<ColorRouter>());
          return CharacterConfigScreen(viewModel: vm);
        },
      ),
      GoRoute(
        path: AppRoutes.characterEdit,
        builder: (context, state) {
          final character = state.extra as CharacterModel?;
          return CharacterEditPage(
            viewModel: CharacterEditViewModel(
              router: context.read<ColorRouter>(),
              character: character,
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.friendsHub,
        builder: (context, state) {
          return FriendsHubScreen(
            viewModel: FriendsHubViewModel(
              router: context.read<ColorRouter>(),
            ),
          );
        },
      ),
      GoRoute(
        path: '${AppRoutes.personaChat}/:characterId',
        builder: (context, state) {
          final characterId = state.pathParameters['characterId'] ?? '';
          return PersonaChatScreen(
            viewModel: PersonaChatViewModel(
              router: context.read<ColorRouter>(),
              initialCharacterId: characterId,
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.calendar,
        builder: (context, state) {
          final initialDate =
              state.extra as DateTime? ?? LogicalDay.dateOf(DateTime.now());
          final vm = CalendarViewModel(
            router: context.read<ColorRouter>(),
            initialDate: initialDate,
          );
          vm.fetchMonthData(DateTime(initialDate.year, initialDate.month));
          return CalendarScreen(initialDate: initialDate, viewModel: vm);
        },
      ),
      GoRoute(
        path: AppRoutes.chatHistory,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final agentName = extra['agentName'] as String?;
          final title = extra['title'] as String?;
          final vm = ChatViewModel(
            router: context.read<ColorRouter>(),
            agentName: agentName,
          );
          return ChatHistoryScreen(
            viewModel: vm,
            agentName: agentName,
            title: title,
          );
        },
      ),
      GoRoute(
        path: '${AppRoutes.timelineCardDetail}/:id',
        builder: (context, state) {
          final cardId = state.pathParameters['id'] ?? '';
          return TimelineCardDetailScreen(cardId: cardId);
        },
      ),
      GoRoute(
        path: AppRoutes.personalCenter,
        builder: (_, __) => const PersonalCenterScreen(),
      ),
      GoRoute(
        path: AppRoutes.tavernImport,
        builder: (_, __) => const TavernImportScreen(),
      ),
    ],
  );
}
