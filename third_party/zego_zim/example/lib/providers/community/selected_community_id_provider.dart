import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedCommunityIDProvider = StateProvider.autoDispose<String>(
  (ref) => '',
);
