import 'pdf_page_model.dart';

class PdfPagesResponseModel {
  const PdfPagesResponseModel({
    required this.source,
    required this.totalPagesInPdf,
    required this.extractedFromPage,
    required this.extractedToPage,
    required this.extractedPageCount,
    required this.pages,
  });

  final String source;
  final int totalPagesInPdf;
  final int extractedFromPage;
  final int extractedToPage;
  final int extractedPageCount;
  final List<PdfPageModel> pages;

  factory PdfPagesResponseModel.fromDecodedJson(dynamic json) {
    if (json is List<dynamic>) {
      final pages = json
          .asMap()
          .entries
          .map(
            (entry) => PdfPageModel(
              page: entry.key + 1,
              text: entry.value as String? ?? '',
            ),
          )
          .toList();

      return PdfPagesResponseModel(
        source: '',
        totalPagesInPdf: pages.length,
        extractedFromPage: pages.isEmpty ? 0 : 1,
        extractedToPage: pages.length,
        extractedPageCount: pages.length,
        pages: pages,
      );
    }

    return PdfPagesResponseModel.fromJson(json as Map<String, dynamic>);
  }

  factory PdfPagesResponseModel.fromJson(Map<String, dynamic> json) {
    final pagesJson = json['pages'] as List<dynamic>? ?? [];

    return PdfPagesResponseModel(
      source: json['source'] as String? ?? '',
      totalPagesInPdf: json['totalPagesInPdf'] as int? ?? 0,
      extractedFromPage: json['extractedFromPage'] as int? ?? 0,
      extractedToPage: json['extractedToPage'] as int? ?? 0,
      extractedPageCount: json['extractedPageCount'] as int? ?? 0,
      pages: pagesJson
          .map((page) => PdfPageModel.fromJson(page as Map<String, dynamic>))
          .toList(),
    );
  }
}
