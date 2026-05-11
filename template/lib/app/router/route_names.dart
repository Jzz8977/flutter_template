class RouteNames {
  RouteNames._();

  // 顶层
  static const splash = 'splash';
  static const login = 'login';
  static const register = 'register';
  static const forgotPassword = 'forgot-password';

  // 底部导航 Tabs
  static const home = 'home';
  static const chat = 'chat';
  static const chatRoom = 'chat-room';
  static const files = 'files';
  static const profile = 'profile';

  // 个人中心子页
  static const profileEdit = 'profile-edit';
  static const profileAvatar = 'profile-avatar';
  static const profileChangePassword = 'profile-change-password';
  static const profileAbout = 'profile-about';

  // 设置
  static const settings = 'settings';

  // 演示
  static const showcase = 'showcase';
  static const showcaseForms = 'showcase-forms';
  static const showcaseToast = 'showcase-toast';
  static const showcaseDialog = 'showcase-dialog';
  static const showcaseLoading = 'showcase-loading';

  // 工具
  static const pdfViewer = 'pdf-viewer';
  static const modelViewer = 'model-viewer';
  static const camera = 'camera';
}

class RoutePaths {
  RoutePaths._();

  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';

  static const home = '/home';
  static const chat = '/chat';
  static const chatRoom = 'room/:roomId';
  static const files = '/files';
  static const profile = '/profile';

  static const profileEdit = 'edit';
  static const profileAvatar = 'avatar';
  static const profileChangePassword = 'change-password';
  static const profileAbout = 'about';

  static const settings = '/settings';

  static const showcase = '/showcase';
  static const showcaseForms = 'forms';
  static const showcaseToast = 'toast';
  static const showcaseDialog = 'dialog';
  static const showcaseLoading = 'loading';

  static const pdfViewer = '/pdf-viewer';
  static const modelViewer = '/model-viewer';
  static const camera = '/camera';
}
