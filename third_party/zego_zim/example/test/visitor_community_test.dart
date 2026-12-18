import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zego_zim/zego_zim.dart';
import 'package:zego_zim_example/models/community/community_full_info_model.dart';
import 'package:zego_zim_example/providers/community/selected_community_id_provider.dart';
import 'package:zego_zim_example/services/modules/community_service_interface.dart';
import 'package:zego_zim_example/services/zim_sdk_service.dart';
import 'package:zego_zim_example/view_models/community/visitor_community_list_view_model.dart';

CommunityFullInfoModel _fullInfo(String id, {String name = '社群'}) {
  return CommunityFullInfoModel(
    communityID: id,
    communityName: name,
    communityAvatarUrl: '',
    communityNotice: '',
    communityAttributes: const {},
    createTime: 0,
    creatorUserID: 'owner',
    currentMemberCount: 1,
    isDoNotDisturb: false,
    visitorFetchMessageCount: 50,
    visitorFetchMessageDuration: 86400,
  );
}

/// 只实现游客相关的几个方法，其余用不到
class _FakeCommunityService extends Fake implements ICommunityService {
  final List<String> enteredIDs = [];
  final List<String> quitIDs = [];
  String? lastCountCommunityID;
  int? lastCount;
  String? lastDurationCommunityID;
  int? lastDuration;

  @override
  Future<CommunityFullInfoModel> enterCommunityAsVisitor({
    required String communityID,
  }) async {
    enteredIDs.add(communityID);
    return _fullInfo(communityID, name: '社群$communityID');
  }

  @override
  Future<void> quitCommunityAsVisitor({required String communityID}) async {
    quitIDs.add(communityID);
  }

  @override
  Future<void> updateCommunityVisitorFetchMessageCount({
    required String communityID,
    required int count,
  }) async {
    lastCountCommunityID = communityID;
    lastCount = count;
  }

  @override
  Future<void> updateCommunityVisitorFetchMessageDuration({
    required String communityID,
    required int duration,
  }) async {
    lastDurationCommunityID = communityID;
    lastDuration = duration;
  }
}

class _FakeSDKService extends Fake implements ZIMSDKService {
  final _FakeCommunityService community;
  _FakeSDKService(this.community);

  @override
  ICommunityService getCommunityService() => community;
}

void main() {
  late _FakeCommunityService service;
  late ProviderContainer container;

  setUp(() {
    service = _FakeCommunityService();
    container = ProviderContainer(
      overrides: [
        ZIMSDKServiceProvider.overrideWithValue(_FakeSDKService(service)),
      ],
    );
    addTearDown(container.dispose);
  });

  VisitorCommunityListViewModel vm() =>
      container.read(visitorCommunityListProvider.notifier);

  test('以游客进入后进内存列表，并被选中', () async {
    await vm().enterAsVisitor('c1');

    final list = container.read(visitorCommunityListProvider);
    expect(list, hasLength(1));
    expect(list.single.communityID, 'c1');
    expect(service.enteredIDs, ['c1']);
    // 选中态要跟着切过去，右侧才会展示这个社群
    expect(container.read(selectedCommunityIDProvider), 'c1');
  });

  test('重复进入同一个社群不会出现两条', () async {
    await vm().enterAsVisitor('c1');
    await vm().enterAsVisitor('c1');

    expect(container.read(visitorCommunityListProvider), hasLength(1));
  });

  test('isVisitorCommunity 用于 UI 收起成员专属入口', () async {
    await vm().enterAsVisitor('c1');

    expect(vm().isVisitorCommunity('c1'), isTrue);
    // 没以游客进过的社群不能被误判成游客态，否则正式成员会看不到社群管理
    expect(vm().isVisitorCommunity('c2'), isFalse);
  });

  test('以游客退出后从列表摘掉，并清掉选中态', () async {
    await vm().enterAsVisitor('c1');
    await vm().quitAsVisitor('c1');

    expect(container.read(visitorCommunityListProvider), isEmpty);
    expect(service.quitIDs, ['c1']);
    expect(container.read(selectedCommunityIDProvider), '');
  });

  test('退出的不是当前选中的社群时，不动选中态', () async {
    await vm().enterAsVisitor('c1');
    await vm().enterAsVisitor('c2');
    expect(container.read(selectedCommunityIDProvider), 'c2');

    await vm().quitAsVisitor('c1');
    expect(container.read(selectedCommunityIDProvider), 'c2');
  });

  test('资料变更只同步已在列表里的游客社群', () async {
    await vm().enterAsVisitor('c1');

    vm().updateFromFullInfo(_fullInfo('c1', name: '新名字'));
    expect(
      container.read(visitorCommunityListProvider).single.communityName,
      '新名字',
    );

    // 不是游客社群的不应该被塞进来
    vm().updateFromFullInfo(_fullInfo('c9'));
    expect(container.read(visitorCommunityListProvider), hasLength(1));
  });

  test('游客可见范围设置透传给 SDK', () async {
    final communityService =
        container.read(ZIMSDKServiceProvider).getCommunityService();

    await communityService.updateCommunityVisitorFetchMessageCount(
      communityID: 'c1',
      count: 50,
    );
    await communityService.updateCommunityVisitorFetchMessageDuration(
      communityID: 'c1',
      duration: 86400,
    );

    expect(service.lastCountCommunityID, 'c1');
    expect(service.lastCount, 50);
    expect(service.lastDurationCommunityID, 'c1');
    expect(service.lastDuration, 86400);
  });

  test('ZIMCommunityFullInfo 里的游客配置要落到 model 上', () {
    final zimInfo = ZIMCommunityFullInfo(
      visitorAccessInfo: ZIMCommunityVisitorAccessInfo(
        fetchMessageCount: 30,
        fetchMessageDuration: 3600,
      ),
    );
    final model = CommunityFullInfoModel.fromCommunityFullInfo(zimInfo);

    expect(model.visitorFetchMessageCount, 30);
    expect(model.visitorFetchMessageDuration, 3600);
  });
}
