import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../utils/api_endpoints.dart';
import 'profile_models.dart';

const kOthersOption = 'Others';

const kMaritalStatuses = ['Married', 'Unmarried', 'Divorced', 'Widowed'];

/// Used until the admin-managed list loads, or if the request fails.
const kFallbackNativeVillages = ['Ghanera'];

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

Future<List<String>> _fetchOptions(
  Dio dio,
  String endpoint,
  List<String> fallback,
) async {
  try {
    final response = await dio.get(endpoint);
    final data = response.data['data'];
    if (data is List) {
      final names = data
          .map((e) => (e is Map ? e['name'] : e)?.toString().trim() ?? '')
          .where((e) => e.isNotEmpty && e != kOthersOption)
          .toSet()
          .toList();
      if (names.isNotEmpty) return names;
    }
  } catch (_) {}
  return fallback;
}

final gotraListProvider = FutureProvider<List<String>>(
  (ref) => _fetchOptions(
    ref.watch(apiClientProvider),
    ApiEndpoints.profileGotras,
    kCommunityGotras,
  ),
);

final nativeVillageListProvider = FutureProvider<List<String>>(
  (ref) => _fetchOptions(
    ref.watch(apiClientProvider),
    ApiEndpoints.profileNativeVillages,
    kFallbackNativeVillages,
  ),
);
