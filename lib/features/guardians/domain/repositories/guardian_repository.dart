import '../../../auth/domain/entities/guardian.dart';
import '../../../children/domain/entities/child.dart';
import '../../../daycares/domain/entities/daycare.dart';

class MonitoringSummary {
  final int totalChildren;
  final int totalDaycares;
  final int activeAlerts;
  final List<Child> children;

  const MonitoringSummary({
    required this.totalChildren,
    required this.totalDaycares,
    required this.activeAlerts,
    required this.children,
  });
}

abstract class GuardianRepository {
  Future<Guardian> getMyProfile();
  Future<List<Daycare>> getMyDaycares();
  Future<List<Child>> getMyChildren();
  Future<MonitoringSummary> getMyMonitoringSummary();
}
