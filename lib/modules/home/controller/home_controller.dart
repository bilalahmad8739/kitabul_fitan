import 'package:flutter/material.dart';

import '../model/home_model.dart';
import '../model/pdf_page_model.dart';
import '../repository/home_local_repository.dart';

class HomeController extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<PdfPageModel> _pages = [];
  int _currentIndex = 0;

  final HomeLocalRepository _repository = HomeLocalRepository();

  final HomeModel homeModel = const HomeModel(
    title: 'Kitabul Fitan',
    description: 'Read extracted PDF content locally and move page by page.',
    buttonLabel: 'Next Page',
    countLabel: 'Current Page',
  );

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<PdfPageModel> get pages => _pages;
  int get currentIndex => _currentIndex;
  int get totalPages => _pages.length;
  bool get hasPages => _pages.isNotEmpty;
  bool get canGoPrevious => _currentIndex > 0;
  bool get canGoNext => hasPages && _currentIndex < _pages.length - 1;

  PdfPageModel? get currentPage {
    if (!hasPages) {
      return null;
    }

    return _pages[_currentIndex];
  }

  Future<void> loadPdfPages() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _repository.fetchPdfPages();
      _pages = response.pages;
      _currentIndex = 0;
    } catch (_) {
      _errorMessage = 'Failed to load local PDF pages.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void goToNextPage() {
    if (!canGoNext) {
      return;
    }

    _currentIndex++;
    notifyListeners();
  }

  void goToPreviousPage() {
    if (!canGoPrevious) {
      return;
    }

    _currentIndex--;
    notifyListeners();
  }

  bool goToPage(int pageNumber) {
    if (!hasPages) {
      return false;
    }

    final index = _pages.indexWhere((page) => page.page == pageNumber);

    if (index == -1) {
      return false;
    }

    _currentIndex = index;
    notifyListeners();
    return true;
  }
}
