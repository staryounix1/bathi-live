// group_apply_list_test.dart
//
// 群申请表实时查询两个新接口的集成测试（macOS 真实服务端链路）。
// 用例编号对齐设计文档第 5 章 IT-01~14 中可自动化的子集：
//   - IT-02/IT-03：个人申请表主流程（服务端优先、幂等重查）
//   - IT-01 错误路径 / IT-10：指定群审核表（群不存在 → 错误码全链路回流；
//     终态错误不重试）
//   - IT-04：分页语义（末页 nextFlag=0、越界翻页安全）
//   - IT-08 变体：并发调用三路互不干扰（去重断言在原生日志侧）
// 断网降级（IT-05/06/07）需网络注入，归联调；各端桥接编译（IT-14）由
// flutter test 构建本身覆盖。
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/key_center/key_center.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late ZIM zim;

  setUpAll(() async {
    final appConfig = ZIMAppConfig()
      ..appID = KeyCenter.appID
      ..appSign = KeyCenter.appSign;
    zim = ZIM.create(appConfig)!;

    // 每次运行用独立账号，避免与正在运行的 demo（同 appID 自动登录用户）互踢
    final userID = 'it_apply_${DateTime.now().millisecondsSinceEpoch % 1000000}';
    final config = ZIMLoginConfig()..userName = 'it_apply';
    await zim.login(userID, config);
  });

  tearDownAll(() async {
    await zim.logout();
    zim.destroy();
  });

  testWidgets('IT-02/03 个人申请表：服务端优先查询成功且幂等', (tester) async {
    final first = await zim.querySelfGroupApplicationList(
        ZIMGroupApplicationListQueryConfig(count: 20));

    // 服务端优先：请求发出并回调成功（无异常即成功码路径）
    expect(first.applicationList, isA<List<ZIMGroupApplicationInfo>>());
    expect(first.nextFlag, 0); // 该账号无历史申请，单页即末页

    // 无增量时重查：幂等，结果一致
    final second = await zim.querySelfGroupApplicationList(
        ZIMGroupApplicationListQueryConfig(count: 20));
    expect(second.applicationList.length, first.applicationList.length);
    expect(second.nextFlag, first.nextFlag);
  });

  testWidgets('IT-01(错误路径)/IT-10 指定群审核表：群不存在错误码全链路回流',
      (tester) async {
    try {
      await zim.queryGroupApplicationListByGroupID('it_group_not_exist',
          ZIMGroupApplicationListQueryConfig(count: 20));
      fail('占位群 ID 应返回错误码而不是成功');
    } on PlatformException catch (e) {
      // 6000523 = group does not exist（本地同步模块终态错误，透传到 Dart 层）
      expect(e.code, '6000523');
    }
  });

  testWidgets('IT-04 分页：空结果末页 nextFlag=0，越界翻页安全', (tester) async {
    final ret = await zim.querySelfGroupApplicationList(
        ZIMGroupApplicationListQueryConfig(count: 5, nextFlag: 999));
    // 越界 OFFSET 返回空列表且 nextFlag 归零，不抛错、不越界
    expect(ret.applicationList, isEmpty);
    expect(ret.nextFlag, 0);
  });

  testWidgets('IT-08 变体：并发多路调用互不干扰、全部完成', (tester) async {
    // 两路 self + 一路 by-group 并发。by-group 一路用 expectLater 立即挂接
    // 错误匹配（避免被拒绝的 future 在断言挂接前被框架判为未处理异常）。
    final byGroupAssert = expectLater(
      zim.queryGroupApplicationListByGroupID(
          'it_group_not_exist', ZIMGroupApplicationListQueryConfig(count: 10)),
      throwsA(
          isA<PlatformException>().having((e) => e.code, 'code', '6000523')),
    );

    // self 两路并发应全部成功完成（互不挂起、不错乱）
    final results = await Future.wait([
      zim.querySelfGroupApplicationList(ZIMGroupApplicationListQueryConfig(count: 10)),
      zim.querySelfGroupApplicationList(ZIMGroupApplicationListQueryConfig(count: 10)),
    ]);
    expect(results.length, 2);

    await byGroupAssert;
  });
}
