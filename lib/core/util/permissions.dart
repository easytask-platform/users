/// Permission code constants (mirror of the backend PermissionCode catalog).
/// UI capabilities are gated on these via AuthController.can().
class Permissions {
  Permissions._();

  static const userRead = 'user:read';
  static const userManage = 'user:manage';
  static const teamRead = 'team:read';
  static const teamManage = 'team:manage';
  static const roleManage = 'role:manage';
  static const projectManage = 'project:manage';
  static const taskManage = 'task:manage';
  static const taskExecute = 'task:execute';
  static const taskReview = 'task:review';
  static const taskCancel = 'task:cancel';
  static const recurringManage = 'recurring:manage';
  static const dashboardManager = 'dashboard:manager';
  static const dashboardAdmin = 'dashboard:admin';
}
