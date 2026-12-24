import 'package:flutter/foundation.dart';
import 'package:flutter_aop/flutter_aop.dart';

class MonitoringAspect {
  static void register() {
    AopRegistry.instance.register(
      createObservationHooks(
        sink: (event) {
          debugPrint(
            '[${event.phase.name}] '
            '${event.joinPointDescription} '
            'Dauer: ${event.elapsed.inMilliseconds} ms',
          );
        },
      ),
      tag: 'monitoring',
    );
  }
}