import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../utils/api_endpoints.dart';

typedef HomeContent = ({String aboutUs, String villageHistory});

/// Admin-managed text for the Home screen. Empty sections are not rendered.
final homeContentProvider = FutureProvider<HomeContent>((ref) async {
  try {
    final response = await ref
        .watch(apiClientProvider)
        .get(ApiEndpoints.homeContent);
    final data = response.data['data'];
    if (data is Map) {
      return (
        aboutUs: data['aboutUs']?.toString().trim() ?? '',
        villageHistory: data['villageHistory']?.toString().trim() ?? '',
      );
    }
  } catch (_) {}
  return (aboutUs: '', villageHistory: '');
});
