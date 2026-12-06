import 'package:magic_pinecone_course_demo/features/course_selection/data/course_repository.dart';

const courseSharePath = '/magic-pinecone-lite';
const _codeParam = 'c';
// Serial numbers are reused across semesters, so a code is only valid for its own semester.
const _semesterParam = 's';
const _productionShareOrigin = 'https://magic-pinecone.github.io';

Uri buildCourseShareUrl({required Uri baseUri, required String code}) {
  final shareBaseUri = _isLocalDevelopmentUri(baseUri)
      ? Uri.parse(_productionShareOrigin)
      : baseUri;

  return shareBaseUri.replace(
    path: courseSharePath,
    queryParameters: {_semesterParam: courseDataSemester, _codeParam: code},
    fragment: '',
  );
}

bool _isLocalDevelopmentUri(Uri uri) {
  return uri.host == 'localhost' ||
      uri.host == '127.0.0.1' ||
      uri.host == '::1' ||
      uri.host.isEmpty;
}

String? _rawShareCode(Uri uri) {
  final code = uri.queryParameters[_codeParam]?.trim();
  return code == null || code.isEmpty ? null : code;
}

/// The share code in [uri], or null if absent or made for another semester.
String? courseShareCodeFromUri(Uri uri) {
  if (uri.queryParameters[_semesterParam] != courseDataSemester) return null;
  return _rawShareCode(uri);
}

/// Whether [uri] carries a share code from another semester (or from before
/// links carried a semester).
bool hasOtherSemesterShareCode(Uri uri) {
  return _rawShareCode(uri) != null && courseShareCodeFromUri(uri) == null;
}

Uri removeCourseShareCode(Uri uri) {
  if (!uri.queryParameters.containsKey(_codeParam)) return uri;

  final queryParameters = Map<String, String>.from(uri.queryParameters)
    ..remove(_codeParam)
    ..remove(_semesterParam);

  return Uri(
    scheme: uri.scheme,
    userInfo: uri.userInfo,
    host: uri.host,
    port: uri.hasPort ? uri.port : null,
    path: uri.path,
    queryParameters: queryParameters.isEmpty ? null : queryParameters,
    fragment: uri.fragment,
  );
}
