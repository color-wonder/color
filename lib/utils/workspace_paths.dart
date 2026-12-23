import 'package:path/path.dart' as p;

/// 用户工作区托管目录布局的唯一实现。
///
/// 目录约定：`<dataRoot>/workspace/_<userId>/Facts/assets`。
/// 任何需要拼这些目录的地方（服务、工具、UI）都请走这里或
/// `FileSystemService`，不要在页面里再拼字面量。
const String workspaceDirName = 'workspace';
const String factsDirName = 'Facts';
const String assetsDirName = 'assets';

/// 用户工作区根目录：`<dataRoot>/workspace/_<userId>`。
String workspaceDirForUser(String dataRoot, String userId) {
  return p.join(dataRoot, workspaceDirName, '_$userId');
}

/// 用户托管资产目录：`<dataRoot>/workspace/_<userId>/Facts/assets`。
String assetsDirForUser(String dataRoot, String userId) {
  return p.join(workspaceDirForUser(dataRoot, userId), factsDirName, assetsDirName);
}

/// 把本地资产服务器 URL（`http://127.0.0.1:<port>/assets/<userId>/<filename>`）
/// 解析成 `<dataRoot>/workspace/_<userId>/Facts/assets/<filename>` 的绝对路径。
///
/// [Uri.pathSegments] 已经做过一次 percent 解码，这里直接使用，**绝不二次
/// `Uri.decodeComponent`**（文件名里带字面 `%` 时二次解码会抛 FormatException）。
/// 不是本地资产 URL、dataRoot 为空或解析失败时返回 null。
String? localAssetPathFromUrl(String url, {required String? dataRoot}) {
  if (dataRoot == null || !url.startsWith('http://127.0.0.1')) return null;
  try {
    final uri = Uri.parse(url);
    final segments = uri.pathSegments;
    if (segments.length < 3 || segments[0] != assetsDirName) return null;
    final userId = segments[1];
    final assetsDir = assetsDirForUser(dataRoot, userId);
    return p.joinAll(<String>[assetsDir, ...segments.sublist(2)]);
  } catch (_) {
    return null;
  }
}
