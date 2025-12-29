import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/base/route_observer.dart';
import 'package:flutter_pos_sample/app/modules/base/route_resume.dart';

class RouteResumeState extends State<RouteResume> with RouteAware {

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();

  }

  @override
  void didPopNext() {
    super.didPopNext();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onResume();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;

}