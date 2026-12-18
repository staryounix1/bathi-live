import 'package:material_ui/material_ui.dart';

import '../models/live_stream_item.dart';

/// محتوى واجهة الاكتشاف (بطاقات البثوث المقترحة).
const List<String> kCategories = [
  'الكل',
  'ألعاب',
  'موسيقى',
  'دردشة',
  'رياضة',
  'طبخ',
];

const List<LiveStreamItem> kLiveStreams = [
  LiveStreamItem(
    id: '58214',
    hostName: 'نور الشام',
    title: 'جلسة عود وأغاني هادئة 🎸',
    category: 'موسيقى',
    viewers: 12400,
    gradient: [Color(0xFF7B5CFF), Color(0xFFFF3D71)],
    emoji: '🎸',
    verified: true,
  ),
  LiveStreamItem(
    id: '31607',
    hostName: 'أبو حمزة',
    title: 'بث مباشر: رانك PUBG موبايل 🔥',
    category: 'ألعاب',
    viewers: 8730,
    gradient: [Color(0xFF1E88E5), Color(0xFF00C6A7)],
    emoji: '🎮',
    verified: true,
  ),
  LiveStreamItem(
    id: '74219',
    hostName: 'ريم',
    title: 'تحدي طبخ سريع بأربع مكونات 🍳',
    category: 'طبخ',
    viewers: 5210,
    gradient: [Color(0xFFFF9F43), Color(0xFFFF3D71)],
    emoji: '🍳',
  ),
  LiveStreamItem(
    id: '90531',
    hostName: 'خالد',
    title: 'دردشة المساء مع المتابعين ☕',
    category: 'دردشة',
    viewers: 3160,
    gradient: [Color(0xFFFFB199), Color(0xFFCC2B5E)],
    emoji: '☕',
  ),
  LiveStreamItem(
    id: '66402',
    hostName: 'سلمى',
    title: 'تمارين صباحية ونشاط للجسم 🧘‍♀️',
    category: 'رياضة',
    viewers: 2490,
    gradient: [Color(0xFF00B894), Color(0xFF0984E3)],
    emoji: '🧘‍♀️',
  ),
  LiveStreamItem(
    id: '43876',
    hostName: 'فهد',
    title: 'تحليل مباراة اليوم ⚽',
    category: 'رياضة',
    viewers: 6580,
    gradient: [Color(0xFF11998E), Color(0xFF38EF7D)],
    emoji: '⚽',
  ),
  LiveStreamItem(
    id: '22190',
    hostName: 'ليان',
    title: 'رسم مباشر: بورتريه بالألوان 🎨',
    category: 'موسيقى',
    viewers: 1870,
    gradient: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
    emoji: '🎨',
  ),
  LiveStreamItem(
    id: '80345',
    hostName: 'يوسف',
    title: 'قهوة وقهقهة مع أحلى الناس 😂',
    category: 'دردشة',
    viewers: 4210,
    gradient: [Color(0xFFFC5C7D), Color(0xFF6A82FB)],
    emoji: '😂',
  ),
];
