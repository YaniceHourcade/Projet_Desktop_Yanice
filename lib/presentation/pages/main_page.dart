import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:projet_desktop_yanice/applications/providers/project_provider.dart';
import 'package:projet_desktop_yanice/applications/providers/search_provider.dart';
import 'package:projet_desktop_yanice/applications/providers/theme_provider.dart';

import '../widgets/sidebar.dart';
import 'projects_page.dart';
import 'settings_page.dart';
import 'today_page.dart';
import 'week_page.dart';

class MainPage extends ConsumerStatefulWidget {
  const MainPage({super.key});

  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage> {
  int selectedIndex = 0;

  final FocusNode keyboardFocusNode = FocusNode();

  final List<Widget> pages = const [
    ProjectsPage(),
    TodayPage(),
    WeekPage(),
    SettingsPage(),
  ];

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        keyboardFocusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    keyboardFocusNode.dispose();
    super.dispose();
  }

  void _openNewTaskDialog() {
    final selectedProject = ref.read(selectedProjectProvider);

    showDialog(
      context: context,
      builder: (_) => TaskFormDialog(
        forcedProjectId: selectedIndex == 0 ? selectedProject?.id : null,
      ),
    ).then((_) {
      keyboardFocusNode.requestFocus();
    });
  }

  void _toggleSearch() {
    final isVisible = ref.read(searchVisibleProvider);

    ref.read(searchVisibleProvider.notifier).state = !isVisible;

    if (isVisible) {
      ref.read(searchQueryProvider.notifier).state = '';
    }

    keyboardFocusNode.requestFocus();
  }

  void _toggleTheme() {
    ref.read(themeProvider.notifier).toggleTheme();

    keyboardFocusNode.requestFocus();
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) {
      return;
    }

    final isControlPressed = HardwareKeyboard.instance.isControlPressed;

    if (!isControlPressed) {
      return;
    }

    if (event.logicalKey == LogicalKeyboardKey.keyN) {
      _openNewTaskDialog();
    } else if (event.logicalKey == LogicalKeyboardKey.keyF) {
      _toggleSearch();
    } else if (event.logicalKey == LogicalKeyboardKey.keyD) {
      _toggleTheme();
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: keyboardFocusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          keyboardFocusNode.requestFocus();
        },
        child: Scaffold(
          body: Row(
            children: [
              Sidebar(
                selectedIndex: selectedIndex,
                onDestinationSelected: (index) {
                  setState(() {
                    selectedIndex = index;
                  });

                  keyboardFocusNode.requestFocus();
                },
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: pages[selectedIndex],
              ),
            ],
          ),
        ),
      ),
    );
  }
}