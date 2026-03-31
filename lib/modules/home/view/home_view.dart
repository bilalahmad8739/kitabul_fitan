import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/islamic_border_widget.dart';
import '../controller/home_controller.dart';
import '../model/home_model.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final TextEditingController _pageController = TextEditingController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HomeController>();
    final model = controller.homeModel;

    return Scaffold(
      appBar: AppBar(
        title: Text(model.title),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: IslamicBorderWidget(
            width: double.infinity,
            height: double.infinity,
            child: _HomeContent(
              controller: controller,
              model: model,
              pageController: _pageController,
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({
    required this.controller,
    required this.model,
    required this.pageController,
  });

  final HomeController controller;
  final HomeModel model;
  final TextEditingController pageController;

  @override
  Widget build(BuildContext context) {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.errorMessage != null) {
      return Center(
        child: Text(
          controller.errorMessage!,
          style: AppTextStyles.body,
          textAlign: TextAlign.center,
        ),
      );
    }

    final currentPage = controller.currentPage;
    if (currentPage == null) {
      return const Center(
        child: Text(
          'No local pages found.',
          style: AppTextStyles.body,
          textAlign: TextAlign.center,
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _BookHeader(
            title: model.title,
            description: model.description,
            currentPage: currentPage.page,
            totalPages: controller.totalPages,
          ),
          const SizedBox(height: 14),
          _PageJumpBar(
            pageController: pageController,
            currentPage: currentPage.page,
            totalPages: controller.totalPages,
            onSubmit: () {
              final pageNumber = int.tryParse(pageController.text.trim());
              if (pageNumber == null) {
                _showJumpMessage(context, 'Enter a valid page number.');
                return;
              }

              final success = controller.goToPage(pageNumber);
              if (!success) {
                _showJumpMessage(
                  context,
                  'Page not found. Choose between 1 and ${controller.totalPages}.',
                );
                return;
              }

              FocusScope.of(context).unfocus();
            },
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.secondary.withOpacity(0.18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondary.withOpacity(0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Page ${currentPage.page}',
                          style: AppTextStyles.cardTitle,
                        ),
                        const Spacer(),
                        Text(
                          '${controller.currentIndex + 1}/${controller.totalPages}',
                          style: AppTextStyles.subheading.copyWith(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: Scrollbar(
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: SelectableText(
                          currentPage.text.isEmpty
                              ? 'No text available for this page.'
                              : currentPage.text,
                          textAlign: TextAlign.justify,
                          textDirection: TextDirection.rtl,
                          style: AppTextStyles.body.copyWith(
                            fontSize: 18,
                            height: 2.0,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      controller.canGoPrevious ? controller.goToPreviousPage : null,
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Previous'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: controller.canGoNext ? controller.goToNextPage : null,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Next'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showJumpMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _BookHeader extends StatelessWidget {
  const _BookHeader({
    required this.title,
    required this.description,
    required this.currentPage,
    required this.totalPages,
  });

  final String title;
  final String description;
  final int currentPage;
  final int totalPages;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.surface,
            AppColors.background,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.secondary.withOpacity(0.22),
        ),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.heading.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            style: AppTextStyles.subheading.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _HeaderChip(label: 'Page $currentPage'),
              const SizedBox(width: 8),
              _HeaderChip(label: 'Total $totalPages'),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.secondary.withOpacity(0.18),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
        ),
      ),
    );
  }
}

class _PageJumpBar extends StatefulWidget {
  const _PageJumpBar({
    required this.pageController,
    required this.currentPage,
    required this.totalPages,
    required this.onSubmit,
  });

  final TextEditingController pageController;
  final int currentPage;
  final int totalPages;
  final VoidCallback onSubmit;

  @override
  State<_PageJumpBar> createState() => _PageJumpBarState();
}

class _PageJumpBarState extends State<_PageJumpBar> {
  @override
  void initState() {
    super.initState();
    _syncText();
  }

  @override
  void didUpdateWidget(covariant _PageJumpBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentPage != widget.currentPage) {
      _syncText();
    }
  }

  void _syncText() {
    widget.pageController.text = widget.currentPage.toString();
    widget.pageController.selection = TextSelection.collapsed(
      offset: widget.pageController.text.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.secondary.withOpacity(0.18),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: widget.pageController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                hintText: '1 - ${widget.totalPages}',
                hintStyle: AppTextStyles.subheading.copyWith(fontSize: 14),
                filled: true,
                fillColor: AppColors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (_) => widget.onSubmit(),
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: widget.onSubmit,
            child: const Text('Go'),
          ),
        ],
      ),
    );
  }
}
