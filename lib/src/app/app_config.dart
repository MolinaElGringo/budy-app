// @author:     Sebastian Diaz
// Purpose:
// Comments:
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------


/// Feature toggles / flags runtime (dev helpers).
class AppConfig {
  final bool skipAuth; // permet de bypass l'auth en dev
  const AppConfig({this.skipAuth = false});
}
