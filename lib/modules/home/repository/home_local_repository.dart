import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/constants/app_assets.dart';
import '../model/pdf_pages_response_model.dart';

class HomeLocalRepository {
  Future<PdfPagesResponseModel> fetchPdfPages() async {
    final String response =
        await rootBundle.loadString(AppAssets.kitabUlFitanPages);
    final dynamic data = jsonDecode(response);

    return PdfPagesResponseModel.fromDecodedJson(data);
  }
}
