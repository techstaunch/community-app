import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../utils/api_endpoints.dart';
import 'profile_models.dart';

const kOthersOption = 'Others';

/// Stored value -> label shown to the user.
const kManglikOptions = {
  'No': 'Non-Manglik (No)',
  'Yes': 'Manglik (Yes)',
  'Anshik': 'Anshik Manglik',
  "Don't Know": "Don't Know / Not Sure",
};

const kMaritalStatuses = ['Married', 'Unmarried', 'Divorced', 'Widowed'];

/// The backend has no native village list endpoint yet.
const kNativeVillages = ['Ghanera'];

bool isStreetNameRequired(String village) =>
    village.trim().toLowerCase() == 'ghanera';

/// The Different Surname field applies to women who are or have been married.
bool showsDifferentSurname(String? gender, String? maritalStatus) =>
    gender == 'Female' &&
    const ['Married', 'Divorced', 'Widowed'].contains(maritalStatus);

/// Splits a stored full name back into first and last name for editing.
({String first, String last}) splitFullName(
  String? fullName, {
  String? middleName,
  String? surname,
}) {
  var rest = (fullName ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');
  var last = (surname ?? '').trim();
  if (last.isNotEmpty && rest.endsWith(' $last')) {
    rest = rest.substring(0, rest.length - last.length).trim();
  } else {
    final space = rest.indexOf(' ');
    if (space < 0) return (first: rest, last: '');
    last = rest.substring(space + 1);
    final middle = (middleName ?? '').trim();
    if (middle.isNotEmpty && last.startsWith('$middle ')) {
      last = last.substring(middle.length + 1);
    }
    return (first: rest.substring(0, space), last: last);
  }
  final middle = (middleName ?? '').trim();
  if (middle.isNotEmpty && rest.endsWith(' $middle')) {
    rest = rest.substring(0, rest.length - middle.length).trim();
  }
  return (first: rest, last: last);
}

/// Reads an option list from either a bare list or the backend's
/// `{ <listKey>: [names], <itemsKey>: [{name, isOther}] }` shape. The
/// backend's own "Other" entry is dropped: the form adds its Others option.
Future<List<String>> _fetchOptions(
  Dio dio,
  String endpoint,
  String namesKey,
  List<String> fallback,
) async {
  try {
    final response = await dio.get(endpoint);
    final data = response.data['data'];
    final raw = data is Map ? data[namesKey] : data;
    if (raw is List) {
      final names = raw
          .map((e) => (e is Map ? e['name'] : e)?.toString().trim() ?? '')
          .where((e) => e.isNotEmpty && !_isOtherLabel(e))
          .toList();
      if (names.isNotEmpty) return names;
    }
  } catch (_) {}
  return fallback;
}

bool _isOtherLabel(String value) {
  final v = value.toLowerCase();
  return v == 'other' || v == 'others';
}

final gotraListProvider = FutureProvider<List<String>>(
  (ref) => _fetchOptions(
    ref.watch(apiClientProvider),
    ApiEndpoints.profileGotras,
    'gotraNames',
    kCommunityGotras,
  ),
);

final streetListProvider = FutureProvider<List<String>>(
  (ref) => _fetchOptions(
    ref.watch(apiClientProvider),
    ApiEndpoints.profileStreets,
    'streetNames',
    const [],
  ),
);
