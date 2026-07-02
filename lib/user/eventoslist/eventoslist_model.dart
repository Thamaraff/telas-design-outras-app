import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'eventoslist_widget.dart' show EventoslistWidget;
import 'package:flutter/material.dart';

class EventoslistModel extends FlutterFlowModel<EventoslistWidget> {
  ///  State fields for stateful widgets in this page.

  // State field(s) for TabBar widget.
  TabController? tabBarController;
  int get tabBarCurrentIndex =>
      tabBarController != null ? tabBarController!.index : 0;
  int get tabBarPreviousIndex =>
      tabBarController != null ? tabBarController!.previousIndex : 0;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    tabBarController?.dispose();
  }
}
