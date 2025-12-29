
import 'package:flutter/widgets.dart';
import 'package:flutter_pos_sample/app/modules/base/route_resume_state.dart';

class RouteResume extends StatefulWidget {
  final Widget child;
  final VoidCallback onResume;

  const RouteResume({
    super.key,
    required this.child,
    required this.onResume,
  });

  @override
  State<StatefulWidget> createState() => RouteResumeState();
}