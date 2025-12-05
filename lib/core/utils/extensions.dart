import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';

extension GoRouterExtension on BuildContext{
  GoRouter get router => GoRouter.of(this);
  void go(String location) => router.go(location);
  void push(String location) => router.push(location);
}