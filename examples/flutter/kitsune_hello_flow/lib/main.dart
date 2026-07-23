import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_hello_flow/interface/interface.dart';

void main() {
  runApp(const ProviderScope(child: App()));
}
