import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://wshgwxhjtnaxhxbpjsyd.supabase.co',
    anonKey: 'sb_publishable_Li3F2uHJQPkzFQPyzFrooQ_9cBPKmDG',
  );

  runApp(const SmartSorterApp());
}