import 'package:device_apps/device_apps.dart';

class AppService {
  Future<List<ApplicationWithIcon>> getInstalledApps() async {
    final List<Application> apps = await DeviceApps.getInstalledApplications(
      includeAppIcons: true,
      includeSystemApps: false,
      onlyAppsWithLaunchIntent: true,
    );
    apps.sort((a, b) => a.appName.toLowerCase().compareTo(b.appName.toLowerCase()));
    return apps.cast<ApplicationWithIcon>();
  }
}