import '../../../core/utils/pdf_text_sanitizer.dart';

class PdfPageModel {
  const PdfPageModel({
    required this.page,
    required this.text,
  });

  final int page;
  final String text;

  factory PdfPageModel.fromJson(Map<String, dynamic> json) {
    return PdfPageModel(
      page: json['page'] as int,
      text: PdfTextSanitizer.sanitize(json['text'] as String? ?? ''),
    );
  }
}
