// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get brandingTagline => 'コミュニティのためのボイス・ビデオチャット';

  @override
  String get brandingSignIn => 'サインイン';

  @override
  String brandingSignInWith(String provider) {
    return '$provider でサインイン';
  }

  @override
  String brandingHostedBy(String community) {
    return '$community が運営しています。';
  }

  @override
  String get signInServers => 'サーバー';

  @override
  String get signInUnreachable => 'サーバーに接続できません。';

  @override
  String get tryAgain => '再試行';

  @override
  String get cancel => 'キャンセル';

  @override
  String get signInInBrowser => 'ブラウザで続行…';

  @override
  String get signInAccountHelp => '名前、アバター、呼び出しはどこでも引き継がれます。';

  @override
  String get signInOr => 'または';

  @override
  String get signInGuest => 'ゲストとして参加';

  @override
  String get signInGuestName => '名前';

  @override
  String get signInGuestHelp =>
      'ゲストは話したり聞いたりできます。ビデオを共有できるのは招待で許可されている場合だけで、呼び出しは受けられません。';

  @override
  String get signInJoining => '参加しています…';

  @override
  String get signInAsGuest => 'ゲストとして続行';

  @override
  String get signInNobody => 'このサーバーは現在だれも入れません。';

  @override
  String get signInGuestsClosed => 'ゲストのログインは現在停止中です。';

  @override
  String get signInEncrypted => '通話はエンドツーエンドで暗号化されます。';

  @override
  String get signInNameLength => '名前は 1～32 文字です。';

  @override
  String get callMute => 'ミュート';

  @override
  String get callUnmute => 'ミュート解除';

  @override
  String talkHold(String key) {
    return '$key を押しながら話す、クリックでミュート';
  }

  @override
  String get talkHoldHere => '押しながら話す、タップでミュート';

  @override
  String get talkTalking => '声が届いています';

  @override
  String get callCameraOn => 'カメラをオン';

  @override
  String get callCameraOff => 'カメラをオフ';

  @override
  String get callShareScreen => '画面共有';

  @override
  String get callStopSharing => '共有を停止';

  @override
  String get callLeave => '退出';

  @override
  String get callServiceChannel => '通話';

  @override
  String get callServiceInCall => 'ボイス通話中';

  @override
  String get callServiceSharing => '画面を共有中';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsNicknames => '名前の代わりにニックネームを表示';

  @override
  String get settingsNicknamesDetail => 'この表示になるのは自分の画面だけです';

  @override
  String get settingsSystemDefault => 'システムのデフォルト';

  @override
  String get settingsDone => '完了';

  @override
  String chatTitle(String channel) {
    return '$channel のチャット';
  }

  @override
  String get chatVanishes => 'メッセージは最後の投稿から 4 時間後に消えます';

  @override
  String chatClearsInHours(int hours, int minutes) {
    return '誰も書き込まなければ $hours 時間 $minutes 分後に消去されます';
  }

  @override
  String chatClearsInMinutes(int minutes) {
    return '誰も書き込まなければ $minutes 分後に消去されます';
  }

  @override
  String get chatClose => 'チャットを閉じる';

  @override
  String get chatEmpty => 'まだメッセージはありません。挨拶してみましょう！';

  @override
  String get chatLoading => '読み込み中…';

  @override
  String get chatGettingKey => 'チャットの鍵を取得中…';

  @override
  String get chatSendingPicture => '画像を送信中…';

  @override
  String get chatPreparingPicture => '画像を準備中…';

  @override
  String get chatAddPicture => '画像を追加';

  @override
  String chatMessageTo(String channel) {
    return '$channel にメッセージを送信';
  }

  @override
  String get chatSend => '送信';

  @override
  String get chatLocked => 'このデバイスにない鍵で暗号化されています。このデバイスがチャットに参加する前に送信されました。';

  @override
  String get chatGuest => 'ゲスト';

  @override
  String get chatDeleteMessage => 'メッセージを削除';

  @override
  String chatMessageOptions(String name) {
    return '$name のメッセージの操作';
  }

  @override
  String get chatReply => '返信';

  @override
  String get chatCopyText => 'テキストをコピー';

  @override
  String get chatOpenLink => 'リンクを開く';

  @override
  String get chatCopyLink => 'リンクをコピー';

  @override
  String get chatCopied => 'コピーしました。';

  @override
  String get chatPictureQuoted => '画像';

  @override
  String get chatSavePicture => '画像を保存';

  @override
  String get chatPictureSaved => '画像を保存しました。';

  @override
  String get chatPictureNotSaved => '画像を保存できませんでした。';

  @override
  String get chatPictures => '画像';

  @override
  String get chatInvalidMessage => 'メッセージは 1〜2000 文字で、制御文字は使えません。';

  @override
  String chatPictureNotSent(String reason) {
    return '画像を送信できませんでした: $reason';
  }

  @override
  String get pictureFailed => '画像を読み込めませんでした';

  @override
  String get pictureTooLarge => 'この画像は大きすぎます。';

  @override
  String get pictureUnreadable => 'この画像を読み込めません。';

  @override
  String trustNewDevice(String name) {
    return '$name さんが新しいデバイスから参加しました。';
  }

  @override
  String trustMineAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あなたのアカウントに新しいデバイスが $count 台ログインしました。',
    );
    return '$_temp0';
  }

  @override
  String get trustMineChanged => '注意: あなたのアカウントのデバイスが別の鍵で接続しました。';

  @override
  String get personKeyChanged => '注意：この人のデバイス鍵が変わりました。';

  @override
  String get notificationOpen => '開く';

  @override
  String get notificationChannel => 'メッセージと呼び出し';

  @override
  String notificationSummonTitle(String caller) {
    return '$caller さんがあなたを呼んでいます';
  }

  @override
  String notificationSummonBody(String channel) {
    return '$channel に参加';
  }

  @override
  String get signInErrorRefused => 'サインインがキャンセルされました。';

  @override
  String get signInErrorExpired => 'サインインに時間がかかりすぎました。もう一度お試しください。';

  @override
  String get signInErrorBanned => 'このアカウントはこのサーバーで BAN されています。';

  @override
  String get signInErrorUnavailable => '現在、アカウントでのサインインは利用できません。';

  @override
  String get signInErrorFailed => 'サインインに失敗しました。もう一度お試しください。';

  @override
  String get signInErrorProviderGone =>
      'このサーバーではこのサインイン方法が無効になりました。別の方法を選んでください。';

  @override
  String get signInErrorLinkedElsewhere =>
      'このサインインはすでに別のアカウントで使われています。そのアカウントでサインインしてください。';

  @override
  String get signInErrorLinkNeedsAccount =>
      '先にサインインしてから、ウェブ版で別のサインイン方法を追加してください。';

  @override
  String get signInErrorDisabled =>
      'アカウントがサインインプロバイダー側で無効になっています。管理者に有効化を依頼してください。';

  @override
  String get signInNoBrowser => 'サインイン用のブラウザーを開けません。';

  @override
  String get signInBrowserDone => 'サインインしました。このタブを閉じて Wisetalk に戻ってください。';

  @override
  String get signInBrowserFailed => 'サインインできませんでした。Wisetalk に戻ってもう一度お試しください。';

  @override
  String get updatesNotSelfUpdating => 'この Wisetalk のビルドは自動でアップデートされません。';

  @override
  String get updatesCannotCheck => 'アップデートを確認できません。しばらくしてからもう一度お試しください。';

  @override
  String updatesReady(String version) {
    return 'Wisetalk $version の準備ができました。再起動するとアップデートされます。';
  }

  @override
  String updatesAvailable(String version) {
    return 'Wisetalk $version が公開されました。$version にアップデートしてください。';
  }

  @override
  String updatesLatest(String version) {
    return 'Wisetalk $version は最新です。';
  }

  @override
  String get voiceMutedByModerator => 'モデレーターにミュートされました。解除できるのはモデレーターだけです。';

  @override
  String get voiceCameraUnavailable => 'カメラを使用できません。';

  @override
  String get voiceCannotSwitchCamera => 'そのカメラに切り替えられません。';

  @override
  String get voiceScreenUnavailable => '画面共有を使用できません。';

  @override
  String get voiceServerMuted => 'モデレーターにミュートされました。';

  @override
  String voiceServerMutedBy(String by) {
    return '$by があなたをミュートしました。';
  }

  @override
  String get voiceServerUnmuted => 'モデレーターがミュートを解除しました。準備ができたらマイクをオンにしてください。';

  @override
  String voiceServerUnmutedBy(String by) {
    return '$by がミュートを解除しました。準備ができたらマイクをオンにしてください。';
  }

  @override
  String voiceKicked(String reason) {
    return 'チャンネルから退出しました: $reason。';
  }

  @override
  String get voiceCannotConnect => 'ボイスチャンネルに接続できません。';

  @override
  String get voiceMicrophoneUnavailable => 'マイクを使用できません。聞くことはできますが、話すことはできません。';

  @override
  String get voiceCleaningFailed =>
      'このコンピュータでは音声のクリーニングが動作しません。代わりに簡易なノイズ抑制を使っています。';

  @override
  String get voiceListenOnly => 'このチャンネルでは聞くことだけができます。';

  @override
  String get videoYou => 'あなた';

  @override
  String connectionMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get connectionSignedOut => 'ログアウトされました。';

  @override
  String get apiUnreachable => 'サーバーに接続できません。';

  @override
  String get apiUnreachableCheck => 'サーバーに接続できません。アドレスと接続を確認してください。';

  @override
  String get apiNotWisetalk => 'Wisetalk のサーバーではないようです。';

  @override
  String apiRefused(int status) {
    return 'サーバーに拒否されました（$status）。';
  }

  @override
  String get desktopComment => 'ひとつのコミュニティのためのボイス・ビデオチャット';

  @override
  String personYou(String name) {
    return '$name（あなた）';
  }

  @override
  String get personAudioVideoSettings => 'オーディオとビデオの設定…';

  @override
  String personVolume(int percent) {
    return '音量 $percent%';
  }

  @override
  String get personMuteForMe => '自分だけミュート';

  @override
  String get personGuest => 'ゲスト';

  @override
  String get personUnmuteForMe => '自分だけミュート解除';

  @override
  String get moderationServerMute => 'サーバーミュート';

  @override
  String get moderationLiftServerMute => 'サーバーミュートを解除';

  @override
  String get moderationMove => '移動先を選ぶ…';

  @override
  String moderationMoveTitle(String name) {
    return '$name の移動先';
  }

  @override
  String moderationMovedYou(String by, String channel) {
    return '$by があなたを $channel に移動しました。';
  }

  @override
  String get moderationKick => 'チャンネルからキック';

  @override
  String moderationKickGuestTitle(String name) {
    return '$name をキックしますか？';
  }

  @override
  String get moderationKickGuestMessage =>
      'ゲストにはアカウントがないため、1 日の間、同じアドレスからは誰もゲストとして参加できなくなります。オフィスなどでアドレスを共有している人も参加できません。期限前に解除できるのは管理者だけです。';

  @override
  String get personMakeServerAdmin => 'サーバー管理者にする';

  @override
  String get personRemoveServerAdmin => 'サーバー管理者から外す';

  @override
  String personNowAdmin(String name) {
    return '$name はサーバー管理者になりました。';
  }

  @override
  String personNowMember(String name) {
    return '$name はメンバーになりました。';
  }

  @override
  String get moderationBan => 'サーバーから BAN…';

  @override
  String moderationBanTitle(String name) {
    return '$name を BAN しますか？';
  }

  @override
  String moderationBanConfirm(String name) {
    return '$name をこのサーバーから BAN しますか？ セッションはすぐに終了します。';
  }

  @override
  String get moderationBanAction => 'BAN';

  @override
  String moderationBanned(String name) {
    return '$name を BAN しました。';
  }

  @override
  String get moderationBanGuest => 'ゲストを 1 日 BAN…';

  @override
  String moderationBanGuestConfirm(String name) {
    return '$name を退出させ、そのアドレスからのゲスト参加を 1 日ブロックしますか？';
  }

  @override
  String moderationGuestBanned(String name) {
    return '$name を退出させました。アドレスは 1 日ブロックされます。';
  }

  @override
  String channelMakeOwner(String channel) {
    return '$channel のオーナーにする';
  }

  @override
  String channelRemoveOwner(String channel) {
    return '$channel のオーナーから外す';
  }

  @override
  String channelNewOwner(String name, String channel) {
    return '$name が $channel のオーナーになりました。';
  }

  @override
  String channelNoOwner(String channel) {
    return '$channel のオーナーはいなくなりました。';
  }

  @override
  String spaceMakeOwner(String space) {
    return '$space のオーナーにする';
  }

  @override
  String spaceRemoveOwner(String space) {
    return '$space のオーナーから外す';
  }

  @override
  String spaceNewOwner(String name, String space) {
    return '$name が $space のオーナーになりました。';
  }

  @override
  String spaceNoOwner(String space) {
    return '$space のオーナーはいなくなりました。';
  }

  @override
  String channelAudioStereo(int kbps) {
    return '音声 最大 $kbps kbps、ステレオ';
  }

  @override
  String channelAudioMono(int kbps) {
    return '音声 最大 $kbps kbps、モノラル';
  }

  @override
  String get channelJoin => '参加';

  @override
  String get channelOpenChat => 'チャットを開く';

  @override
  String get channelOpenSettings => 'チャンネル設定…';

  @override
  String get channelCopyLink => 'チャンネルのリンクをコピー';

  @override
  String channelLinkCopied(String channel) {
    return '$channel のリンクをコピーしました。';
  }

  @override
  String get channelNotOpen => 'そのチャンネルには参加できません。';

  @override
  String get linkLeaveTitle => 'この通話から抜けますか？';

  @override
  String linkLeaveMessage(String channel) {
    return 'リンクは別の場所につながっています。開くと、$channel の通話から抜けます。';
  }

  @override
  String get inviteCopyLink => '招待リンクをコピー';

  @override
  String inviteCopied(String channel) {
    return '$channel への招待リンクをコピーしました。';
  }

  @override
  String inviteCopiedWithKey(String channel) {
    return '$channel への招待をコピーしました。最初に使われてから 10 分間は誰でも入れます。使われなければ 1 日で失効します。';
  }

  @override
  String inviteCopiedRestricted(String channel) {
    return '$channel への招待リンクをコピーしました。このチャンネルにもともと入れる人だけが使えます。';
  }

  @override
  String get inviteCannotCreate => '招待を作成できませんでした。';

  @override
  String get inviteWithOptions => 'オプションを選んで招待…';

  @override
  String inviteOptionsTitle(String channel) {
    return '$channel への招待';
  }

  @override
  String get inviteWorks => '有効期間';

  @override
  String get inviteDay => '使われるまで';

  @override
  String get inviteDayHint =>
      'リンクは 1 日有効です。最初に使われてから 10 分間は誰でも入れ、その後は使えなくなります。';

  @override
  String inviteDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 日間',
    );
    return '$_temp0';
  }

  @override
  String get inviteOpenHint =>
      'その時までは、リンクを知っている人なら何人でも入れます。招待の一覧と取り消しは Web クライアントにあります。';

  @override
  String get inviteCustom => '日時を指定';

  @override
  String get inviteUntil => '終了日時';

  @override
  String get inviteVideo => 'ゲストのカメラと画面共有';

  @override
  String get inviteOlderServer =>
      'このサーバーで作れるリンクは 1 日だけ有効です。最初に使われてから 10 分間は誰でも入れます。';

  @override
  String inviteCopiedUntil(String channel, String when) {
    return '$channel への招待をコピーしました。$when まで誰でも入れます。';
  }

  @override
  String inviteJoined(String channel) {
    return 'マイクをオフにして $channel に参加しました。';
  }

  @override
  String get spaceNewChannel => 'スペースに新規チャンネル…';

  @override
  String get spaceOpenSettings => 'スペース設定…';

  @override
  String get spaceDelete => 'スペースを削除…';

  @override
  String spaceDeleteConfirm(String space) {
    return 'スペース「$space」を削除しますか？ 中のチャンネルは最上位に移動します。';
  }

  @override
  String get workspaceMoveUp => '上へ移動';

  @override
  String get workspaceMoveDown => '下へ移動';

  @override
  String get workspaceCannotReorder => '並べ替えできませんでした。';

  @override
  String channelSettingsKbps(int kbps) {
    return '$kbps kbps';
  }

  @override
  String channelSettingsKbpsSpeech(int kbps) {
    return '$kbps kbps（会話）';
  }

  @override
  String channelSettingsKbpsMusic(int kbps) {
    return '$kbps kbps（音楽）';
  }

  @override
  String get createNewChannel => '新しいチャンネル';

  @override
  String get createNewSpace => '新しいスペース';

  @override
  String get createSubmit => '作成';

  @override
  String get createChannel => 'チャンネル';

  @override
  String get createSpace => 'スペース';

  @override
  String get createChannelHint => '参加して話せるボイスルーム。専用のチャット付きです。';

  @override
  String get createSpaceHint => 'サイドバーでチャンネルをまとめるフォルダーです。';

  @override
  String get createChannelPlaceholder => 'ブルーチーム';

  @override
  String get channelSettingsTitle => 'チャンネル設定';

  @override
  String get channelSettingsOwnerHint =>
      'オーナーはこのチャンネルを管理します。オーナーを決められるのは管理者だけです。';

  @override
  String channelSettingsDeleteConfirm(String name) {
    return '$name を削除しますか？中にいる全員が切断されます。';
  }

  @override
  String get channelSettingsPeopleAndSound => '人数と音声';

  @override
  String get channelSettingsMaxPeople => '最大人数';

  @override
  String get channelSettingsNoLimit => '制限なし';

  @override
  String get channelSettingsAudioQuality => '音質';

  @override
  String get channelSettingsStereo => 'ステレオ';

  @override
  String get channelSettingsDelete => 'チャンネルを削除…';

  @override
  String get manageSpace => 'スペース';

  @override
  String get manageOwner => 'オーナー';

  @override
  String get manageAccess => 'アクセス';

  @override
  String get spaceSettingsTitle => 'スペース設定';

  @override
  String get spaceSettingsOwnerHint =>
      'オーナーはスペースとその中のすべてのチャンネルを管理します。オーナーを決められるのは管理者だけです。';

  @override
  String get accessAccountsOnly => 'アカウントのみ';

  @override
  String get accessAccountsOnlyDetail =>
      'アカウントを持つ全員。アカウントのあるゲストも入れます。ゲストを入れない場合は「許可リストのみ」を使ってください。';

  @override
  String get accessWhitelistOnly => '許可リストのみ';

  @override
  String get accessHidden => '非表示';

  @override
  String get accessHiddenDetail => '入れない人には見えません';

  @override
  String get accessFromSpace => 'スペースで設定済み';

  @override
  String summonsTitle(String channel) {
    return '$channel に呼び出す';
  }

  @override
  String get summonsSummon => '呼び出す';

  @override
  String get summonsNickname => 'ニックネーム';

  @override
  String get summonsNoMatch => 'ここに来られる人の中に一致する人はいません。';

  @override
  String get summonsHint => '相手に、あなたが待っていることが通知されます。1 人につき 5 分に 1 回までです。';

  @override
  String get summonsSearchFailed => '検索できません。';

  @override
  String get manageDeviceKey => 'デバイス鍵';

  @override
  String manageDeleteTitle(String name) {
    return '$name を削除しますか？';
  }

  @override
  String get manageDelete => '削除';

  @override
  String get manageSave => '保存';

  @override
  String get manageName => '名前';

  @override
  String get manageNone => 'なし';

  @override
  String get manageNobody => 'なし';

  @override
  String get manageSomeoneElse => 'ほかの人';

  @override
  String get manageWhitelistInWeb => '許可リストは今のところウェブ版で編集してください。';

  @override
  String get channelSettingsLimitHint =>
      'チャンネルが満員のときは、管理できる人だけが参加できます。1〜99 人、または制限なし。';

  @override
  String get spaceSettingsAccessHint =>
      'これらの制限はスペース内のすべてのチャンネルに適用されます。チャンネル側では制限を追加することしかできません。許可リストは今のところウェブ版で編集してください。';

  @override
  String get accessWhitelistOnlyListDetail => 'リストにある人とロールのみ';

  @override
  String get summonsWho => '誰を？';

  @override
  String get settingsPictures => '画像';

  @override
  String get profileAddPicture => '画像を追加…';

  @override
  String get profileChangePicture => '画像を変更…';

  @override
  String get profileRemovePicture => '画像を削除';

  @override
  String get profileUploadFailed => '画像をアップロードできません。';

  @override
  String get profileRemoveFailed => '画像を削除できません。';

  @override
  String get saveFailed => '保存できませんでした。';

  @override
  String get settingsAudioVideo => 'オーディオとビデオ';

  @override
  String get settingsMicrophone => 'マイク';

  @override
  String get settingsCamera => 'カメラ';

  @override
  String get settingsOutput => '出力';

  @override
  String get settingsSpeakerphone => 'スピーカーフォン';

  @override
  String get settingsSpeakerphoneDetail =>
      'オフにすると、通話は受話口から聞こえます。接続中のヘッドセットが常に優先されます。';

  @override
  String get microphoneMode => 'マイクのモード';

  @override
  String get microphoneOpen => '常にオン';

  @override
  String get microphonePush => 'プッシュ・トゥ・トーク';

  @override
  String get microphonePushHint => '話すあいだ、キーを押し続けます。キーは「ショートカット」で選べます。';

  @override
  String get microphonePushHintTouch =>
      '話すあいだ、マイクのボタンを押し続けます。軽くタップするとミュートになります。';

  @override
  String get settingsVoiceProcessing => '音声処理';

  @override
  String get settingsVoiceProcessingOff => 'オフ';

  @override
  String get settingsVoiceProcessingStandard => '標準';

  @override
  String get settingsVoiceProcessingIsolation => '声を分離';

  @override
  String get settingsVoiceProcessingOffHint =>
      '音質は最も良くなりますが、ヘッドホンを使ってください。エコーキャンセルがないと、相手の声があなたのスピーカーから戻って聞こえてしまいます。';

  @override
  String get settingsVoiceProcessingStandardHint => '周囲の雑音とエコーを取り除きます。';

  @override
  String get settingsVoiceProcessingIsolationHint =>
      '雑音とエコーを取り除き、あなたが黙っている間は近くの人の声も抑えます。話している間は、近くの声が聞こえることがあります。';

  @override
  String get settingsCues => 'フクロウの効果音';

  @override
  String get settingsCuesDetail =>
      '誰かが来たり去ったりしたときや、ゲームで何かが起きたときにフクロウが鳴きます。ショートカットではカチッと音がします';

  @override
  String get settingsHowly => 'ハウリーの声';

  @override
  String get settingsHowlyDetail => 'ゲームの司会をするフクロウです。声を切ると、セリフは文字だけになります';

  @override
  String get settingsHowlyVolume => '音量';

  @override
  String get settingsHowlyLanguage => '言語';

  @override
  String get settingsHowlyFollows => '表示言語に合わせる';

  @override
  String get aboutHowly =>
      'ハウリーの声は Qwen3-TTS（Apache-2.0）で作った合成音声です。実在の人の声ではありません。';

  @override
  String get gamesHowlyName => 'ハウリー';

  @override
  String get gamesHowlyOpen => '司会のハウリー';

  @override
  String get gamesHowlyRepeat => 'もう一度聞く';

  @override
  String get gamesHowlyVoice => '声';

  @override
  String get settingsPingAndLoss => 'Ping とパケットロスを表示';

  @override
  String get settingsPingAndLossDetail => '通話中の接続アイコンの横に表示';

  @override
  String get deviceTestMicrophone => 'マイクをテスト';

  @override
  String get deviceTestMicrophoneDetail => '話すとバーが動きます';

  @override
  String get deviceTestLevel => 'マイクの音量';

  @override
  String get deviceTestRecord => '5秒間録音して聞く';

  @override
  String get deviceTestRecording => '録音中です。何か話してください…';

  @override
  String get deviceTestPlaying => '再生中…';

  @override
  String get deviceTestSound => 'テスト音を再生';

  @override
  String get deviceTestCamera => 'カメラをテスト';

  @override
  String get deviceTestPreview => 'あなたのカメラ';

  @override
  String get deviceTestHint =>
      'ここで話した内容や映した映像がこのデバイスの外に出ることはありません。設定を閉じるとテストは終わります。';

  @override
  String get deviceTestInCall => 'マイク、スピーカー、カメラをテストするには、通話から退出してください。';

  @override
  String get deviceTestMicrophoneFailed =>
      'マイクを使用できません。接続されているか、システムが Wisetalk に使用を許可しているか確認してください。';

  @override
  String get deviceTestListenFailed => '録音できませんでした。もう一度試すか、別の出力を選んでください。';

  @override
  String get deviceTestSoundFailed => '音を再生できませんでした。別の出力を選んでください。';

  @override
  String get deviceTestCameraFailed =>
      'カメラを使用できません。接続されているか、ほかのアプリが使っていないか、システムが Wisetalk に使用を許可しているか確認してください。';

  @override
  String get settingsSignInMethods => 'サインイン方法';

  @override
  String get settingsSignInMethodsHint => '追加や削除はウェブ版で行えます。';

  @override
  String get summonsHeader => '呼び出し';

  @override
  String get summonsAllow => '他の人からの呼び出しを許可';

  @override
  String get settingsNotificationsHere => 'このデバイスで通知';

  @override
  String get settingsNotificationsHint => 'Wisetalk がバックグラウンドにあるときに表示します。';

  @override
  String get settingsNotifyMessages => '新しいメッセージ';

  @override
  String get settingsNotifyMessagesDetail => '参加中の通話のチャットと、開いたチャット';

  @override
  String get settingsNotifySummons => '呼び出し';

  @override
  String get settingsNotifySummonsDetail => '誰かがあなたをチャンネルに呼び出したとき';

  @override
  String get settingsStayConnected => '接続を維持';

  @override
  String get settingsStayConnectedDetail => 'Wisetalk を閉じていても呼び出しが届きます';

  @override
  String get settingsStayConnectedHint =>
      'Wisetalk は目立たない接続を 1 本だけ保ち、専用の通知を表示します。それでもスリープさせる端末があります。Samsung では「スリープ中のアプリ」から外し、Xiaomi では自動起動をオンにしてください。';

  @override
  String get settingsStayConnectedSteps => 'この端末での設定手順';

  @override
  String get settingsKeepRunning => '閉じても実行を続ける';

  @override
  String get settingsKeepRunningHint =>
      'ウインドウを閉じても隠れるだけで、通話と通知は続きます。トレイまたはアプリの一覧から Wisetalk をもう一度開けます。';

  @override
  String get trayOpen => 'Wisetalk を開く';

  @override
  String get trayQuit => 'Wisetalk を終了';

  @override
  String get stayConnectedTitle => 'Wisetalk は接続中です';

  @override
  String stayConnectedBody(String server) {
    return '$server からの呼び出しを待っています';
  }

  @override
  String get stayConnectedChannel => '接続の維持';

  @override
  String get batteryTitle => 'Wisetalk の接続を維持しますか？';

  @override
  String get batteryBody =>
      'Android は電池を節約するためにアプリをスリープさせるので、呼び出しは Wisetalk を開くまで届きません。電池の最適化から外してください。目立たない接続を 1 本保つだけで、1 時間あたり数 KB です。';

  @override
  String get batteryLater => '後で';

  @override
  String get batteryContinue => '続ける';

  @override
  String get settingsPrivacy => 'プライバシー';

  @override
  String get settingsCrashReports => 'クラッシュレポートを送信';

  @override
  String get settingsCrashReportsHint =>
      'Wisetalk で問題が起きたとき、何がコードのどこで壊れたかを開発者に伝えます。メッセージ、名前、鍵、サーバーは送信しません。';

  @override
  String get settingsAbout => 'このアプリについて';

  @override
  String get settingsShortcuts => 'ショートカット';

  @override
  String get settingsShortcutsRecording =>
      '新しいキーを押してください。Backspace でショートカットを削除、Esc でそのままにします。';

  @override
  String get settingsShortcutsGlobal =>
      '通話中はどのアプリが前面にあっても使えます。それ以外は Wisetalk のウインドウ内でのみ使えます。クリックして変更できます。';

  @override
  String get settingsShortcutsWayland =>
      'Wayland では Wisetalk のウインドウが前面にあるときだけ使えます。クリックして変更できます。';

  @override
  String get settingsShortcutPressKeys => 'キーを押してください…';

  @override
  String get settingsShortcutNone => 'なし';

  @override
  String settingsShortcutTaken(String keys, String action) {
    return '$keys はすでに「$action」に使われています。';
  }

  @override
  String get settingsSystemShortcuts => 'どのアプリでも使えるショートカット';

  @override
  String get settingsSystemShortcutsHint =>
      '通話中はどのアプリが前面にあっても使えます。キーはシステムが割り当て、システムの設定で管理します。';

  @override
  String get settingsSystemShortcutsTalk =>
      'GNOME では、話すときのキーを押しているあいだにほかのキーを押すと、マイクがオフになります。';

  @override
  String get settingsSystemShortcutsSetUp => '設定…';

  @override
  String get settingsSystemShortcutsChange => 'システム設定で変更…';

  @override
  String get shortcutTalk => '話すときのキー';

  @override
  String get shortcutToggleMute => 'マイクのオン／オフ';

  @override
  String get shortcutToggleAway => '離席／復帰';

  @override
  String get shortcutMute => 'マイクをオフ';

  @override
  String get shortcutUnmute => 'マイクをオン';

  @override
  String get shortcutUnusableKey => 'そのキーはショートカットに使えません。';

  @override
  String shortcutTyping(String first, String second) {
    return '$first か $second を加えるか、F1〜F24 を使ってください。';
  }

  @override
  String shortcutReserved(String keys) {
    return '$keys はシステムまたはすべてのアプリで使われています。';
  }

  @override
  String get sheetDiscardTitle => '変更を破棄しますか？';

  @override
  String get sheetDiscardMessage => 'ここでの変更はまだ保存されていません。';

  @override
  String get sheetDiscard => '破棄';

  @override
  String get sheetKeepEditing => '編集を続ける';

  @override
  String serversRemoveTitle(String server) {
    return '$server を削除しますか？';
  }

  @override
  String get serversRemoveMessage =>
      'このデバイスはサーバーからサインアウトし、登録を削除します。アドレスを入力すれば、また追加できます。';

  @override
  String get serversRemove => '削除';

  @override
  String get serversAddressHelp => 'コミュニティの運営者にアドレスを聞いてください。';

  @override
  String get serversConnecting => '接続中…';

  @override
  String get serversConnect => '接続';

  @override
  String get serversWhich => 'あなたのコミュニティはどのサーバーにありますか？';

  @override
  String get serversYours => 'あなたのサーバー';

  @override
  String get serversAddMenu => 'サーバーを追加…';

  @override
  String get serversAddTitle => 'サーバーを追加';

  @override
  String get serversBadAddress => 'サーバーのアドレスを入力してください（例: talk.example.com）。';

  @override
  String get serversTooNew =>
      'このサーバーはこのアプリより新しいバージョンです。参加するには Wisetalk をアップデートしてください。';

  @override
  String get serversTooOld => 'このサーバーは古い Wisetalk で動いています。管理者にアップデートを依頼してください。';

  @override
  String serversTooOldVersion(String version) {
    return 'このサーバーは古い Wisetalk（$version）で動いています。管理者にアップデートを依頼してください。';
  }

  @override
  String get serversAddress => 'アドレス';

  @override
  String get serversMore => 'その他';

  @override
  String get serversRemoveServer => 'サーバーを削除';

  @override
  String get channelSomeChannel => 'チャンネル';

  @override
  String workspaceMessageTitle(String name, String channel) {
    return '$channel の $name';
  }

  @override
  String get workspaceMessageEncrypted => '暗号化されたメッセージを送信しました。';

  @override
  String get workspaceMessagePicture => '画像を送信しました。';

  @override
  String summonPushed(String name) {
    return '$name に通知が届きました。';
  }

  @override
  String get summonPushedSomeone => '通知が届きました。';

  @override
  String summonNotPushed(String name) {
    return '$name を呼び出しました。通知がオフのため、開いている Wisetalk にだけ表示されます。';
  }

  @override
  String get summonNotPushedSomeone =>
      '呼び出しました。通知がオフのため、開いている Wisetalk にだけ表示されます。';

  @override
  String summonReceived(String from, String channel) {
    return '$from があなたを $channel に呼び出しています。';
  }

  @override
  String get workspaceRoleChangedOwner => 'サーバーでのあなたのロールがオーナーになりました。';

  @override
  String get workspaceRoleChangedAdmin => 'サーバーでのあなたのロールが管理者になりました。';

  @override
  String get workspaceRoleChangedModerator => 'サーバーでのあなたのロールがモデレーターになりました。';

  @override
  String get workspaceRoleChangedMember => 'サーバーでのあなたのロールがメンバーになりました。';

  @override
  String get workspaceRoleChangedGuest => 'サーバーでのあなたのロールがゲストになりました。';

  @override
  String get takeOverTitle => 'このデバイスから参加しますか？';

  @override
  String takeOverSameChannel(String channel) {
    return 'すでに別のデバイスまたはタブで $channel にいます。ここで $channel に参加すると、そちらの通話から抜けます。';
  }

  @override
  String takeOverOtherChannel(String there, String here) {
    return '別のデバイスまたはタブで $there にいます。ここで $here に参加すると、そちらの通話から抜けます。';
  }

  @override
  String get takeOverElsewhere => '別のデバイスまたはタブで通話中です。ここで参加すると、そちらの通話から抜けます。';

  @override
  String get takeOverJoinHere => 'ここで参加';

  @override
  String get workspaceShowChannels => 'チャンネルを表示';

  @override
  String get workspaceHideChannels => 'チャンネルを隠す';

  @override
  String workspaceInVoice(int count) {
    return '$count 人が通話中';
  }

  @override
  String get workspaceCreateTitle => '新規チャンネルまたはスペース';

  @override
  String get workspaceStatusConnecting => '接続中…';

  @override
  String get workspaceStatusOffline => 'オフライン…';

  @override
  String get workspaceEmptyAdmin => 'チャンネルはまだありません。+ ボタンで作成できます。';

  @override
  String get workspaceEmpty => 'チャンネルはまだありません。管理者が追加できます。';

  @override
  String get workspaceMore => 'その他';

  @override
  String get workspaceCheckForUpdates => 'アップデートを確認';

  @override
  String get workspaceChangeServer => 'サーバーを変更';

  @override
  String get workspaceSignOut => 'サインアウト';

  @override
  String get personMutedForYou => '自分だけミュート中';

  @override
  String get awayTitle => '離席中';

  @override
  String get awayDescription => '離席中：マイクとサウンドはオフ';

  @override
  String get handRaise => '手を挙げる';

  @override
  String get handLower => '手を下ろす';

  @override
  String get handRaised => '挙手中';

  @override
  String get callMutedByModerator => 'モデレーターによりミュート中';

  @override
  String workspaceDrag(String name) {
    return '$name をドラッグ';
  }

  @override
  String get workspaceDropEndHint => 'ここにドロップすると末尾に移動します';

  @override
  String workspaceUpdateDownloaded(String version) {
    return 'Wisetalk $version をダウンロードしました';
  }

  @override
  String workspaceUpdateOut(String version) {
    return 'Wisetalk $version が公開されました';
  }

  @override
  String get workspaceRestartToUpdate => '再起動してアップデート';

  @override
  String workspaceUpdateTo(String version) {
    return '$version にアップデート';
  }

  @override
  String get workspaceWelcomeTitle => 'ボイスチャンネルを選択';

  @override
  String get workspaceWelcomeHint => 'チャンネルをクリックすると参加します。';

  @override
  String get callJoining => '参加しています…';

  @override
  String get callWaitingForKey => '通話の鍵を待っています…';

  @override
  String get callEncrypted => 'エンドツーエンド暗号化';

  @override
  String videoScreen(String name) {
    return '$name · 画面';
  }

  @override
  String get videoSharing => '画面を共有しています';

  @override
  String videoPage(int page, int pages) {
    return '$pages ページ中 $page ページ';
  }

  @override
  String get videoPagePrevious => '前のページ';

  @override
  String get videoPageNext => '次のページ';

  @override
  String get videoFullScreen => '全画面表示';

  @override
  String get videoExitFullScreen => '全画面表示を終了';

  @override
  String get videoFloat => 'ほかのアプリの手前に表示';

  @override
  String get videoDock => 'Wisetalk に戻る';

  @override
  String get videoFloatByHand =>
      'ほかのウインドウより手前に表示するには、タイトルバーを右クリックして「常に手前に表示」をオンにしてください。';

  @override
  String get connectionExcellent => '非常に良好';

  @override
  String get connectionGood => '良好';

  @override
  String get connectionPoor => '不安定';

  @override
  String get connectionLost => '切断';

  @override
  String get connectionChecking => '確認中';

  @override
  String connectionStatus(String quality) {
    return '接続: $quality';
  }

  @override
  String get connectionLabel => '接続';

  @override
  String connectionShort(String ping, String loss) {
    return '$ping · ロス $loss';
  }

  @override
  String connectionPingLoss(String ping, String loss) {
    return 'Ping $ping、ロス $loss';
  }

  @override
  String get connectionPing => 'Ping';

  @override
  String get connectionOutgoingLoss => '送信パケットロス';

  @override
  String get connectionIncomingLoss => '受信パケットロス';

  @override
  String get connectionJitter => 'ジッター';

  @override
  String get connectionMicrophone => 'マイク';

  @override
  String get connectionNotSending => '送信していません';

  @override
  String connectionKilobits(int value) {
    return '$value kbps';
  }

  @override
  String get screenShareTitle => '画面を共有';

  @override
  String get screenShareAction => '共有';

  @override
  String get screenShareBestFor => '用途';

  @override
  String get screenShareAndroidHint =>
      '次に Android が、画面全体と 1 つのアプリのどちらを共有するか尋ねます。';

  @override
  String get screenShareWaylandHint => '共有する画面またはウィンドウをシステムが尋ねます。';

  @override
  String get screenShareText => 'テキストとスライド';

  @override
  String get screenShareTextDetail => '鮮明で軽量：毎秒数フレーム。';

  @override
  String get screenShareMotion => '動画とゲーム';

  @override
  String get screenShareMotionDetail => 'なめらか：毎秒 30 フレーム。送る側と受ける側の負荷が増えます。';

  @override
  String get screenShareSource => '画面またはウィンドウ';

  @override
  String get screenShareSound => '音声を共有';

  @override
  String get screenShareSoundWindow => 'このウィンドウのアプリの音だけです。';

  @override
  String get screenShareSoundScreen => '聞こえているすべての音（通話を除く）。';

  @override
  String get screenShareSoundAny => 'ウィンドウならそのアプリの音、画面なら聞こえているすべての音（通話を除く）。';

  @override
  String get screenShareSoundPhone =>
      'スマートフォンで再生中のすべての音（通話を除く）。許可していないアプリもあります。';

  @override
  String get screenShareListFailed => '画面とウィンドウの一覧を取得できません。';

  @override
  String get screenShareChooseTitle => '画面を選択';

  @override
  String get screenShareChooseHint =>
      'システムのウィンドウで共有する画面を選んでください。Wisetalk は再起動するまで同じ画面を使います。毎回選んだりウィンドウ単位で共有したりするには、GStreamer 用の PipeWire プラグインをインストールしてください。';

  @override
  String get soundStream => '音声を配信…';

  @override
  String get soundStop => '音声の配信を停止';

  @override
  String get soundEnd => '停止';

  @override
  String soundTaken(String name) {
    return '$name さんがすでに音声を配信しています。';
  }

  @override
  String get soundTitle => '音声を配信';

  @override
  String get soundStart => '配信';

  @override
  String get soundPrograms => '再生中';

  @override
  String get soundOpenPrograms => '開いているアプリ';

  @override
  String get soundEverything => 'Wisetalk 以外のすべて';

  @override
  String get soundNothing => '再生中のアプリはありません。何か再生するとここに表示されます。';

  @override
  String get soundHint =>
      'ヘッドホンを使ってください。使わないと、流れた音がマイクにも入ります。ほかの人には、アプリ側で設定した音量で聞こえます。';

  @override
  String get soundHintMac =>
      'Mac では音声はモノラルで配信されます。マイクがオンの間は声と混ざって届くため、ほかの人が配信の音量だけを下げることはできません。macOS で Wisetalk に画面収録を許可する必要があります。';

  @override
  String get soundName => '再生するもの';

  @override
  String get soundOptional => '任意';

  @override
  String get soundScreenFirst => '画面共有ですでに音声が流れています。先に共有を停止してください。';

  @override
  String get soundFailed => '音声を配信できません。';

  @override
  String get soundQuit => 'アプリが終了したため、音声の配信も終了しました。';

  @override
  String get soundEnded => '音声の配信が終了しました。';

  @override
  String get soundStrip => '音声の配信';

  @override
  String soundStreams(String name) {
    return '$name さんが音声を配信中';
  }

  @override
  String get soundYours => 'あなたが音声を配信中';

  @override
  String get soundMark => '音声を配信中';

  @override
  String get soundVolume => '配信の音量';

  @override
  String get soundMute => '配信を自分だけミュート';

  @override
  String get soundUnmute => '配信のミュートを解除';

  @override
  String get problemOnlyManagersStreamSound => '音声を配信できるのは、チャンネルを管理している人だけです。';

  @override
  String get problemSoundTitleLength => 'タイトルは 60 文字までです。';

  @override
  String get problemNotSignedIn => 'サインインしていません。';

  @override
  String get problemAccountRequired => '先にアカウントでサインインしてください。';

  @override
  String get problemAccountBanned => 'このアカウントは BAN されています。';

  @override
  String get problemSignedOutByProvider =>
      'サインインプロバイダーによってサインアウトされました。もう一度サインインしてください。';

  @override
  String get problemServiceAccount =>
      'このトークンは人ではなくサービスのものです。ご自身のアカウントでサインインしてください。';

  @override
  String get problemSignInUnavailable =>
      'サインインプロバイダーが応答していません。1 分ほどしてからお試しください。';

  @override
  String get problemLastIdentity =>
      'これが唯一のサインイン方法です。削除する前に、ウェブ版で別の方法を追加してください。';

  @override
  String get problemSignInCodeInvalid => 'このサインインコードは無効になりました。もう一度サインインしてください。';

  @override
  String get problemBrowserCheckMissing =>
      'ブラウザーの確認が行われていません。再読み込みしてもう一度お試しください。';

  @override
  String get problemBrowserCheckFailed => 'ブラウザーの確認に失敗しました。再読み込みしてもう一度お試しください。';

  @override
  String get problemBrowserCheckExpired => 'ブラウザーの確認の有効期限が切れました。もう一度お試しください。';

  @override
  String get problemGuestSignInClosed =>
      '現在、ゲストのサインインは停止中です。アカウントでサインインしてください。';

  @override
  String get problemGuestAddressBlocked => 'このアドレスからのゲストは一時的にブロックされています。';

  @override
  String get problemTooManyGuests => '現在ゲストが多すぎます。後でもう一度試すか、アカウントでサインインしてください。';

  @override
  String get problemTooManyGuestSignIns =>
      'このアドレスからのゲストのサインインが多すぎます。後でもう一度お試しください。';

  @override
  String get problemNameBelongsToAccount => 'この名前はアカウントで使われています。';

  @override
  String get problemAccountsCantBeGuests => 'アカウントはゲストになれません。';

  @override
  String get problemNoSuchAccount => 'このアカウントは存在しません。';

  @override
  String get problemNoSuchChannel => 'このチャンネルはもう存在しません。';

  @override
  String get problemNoSuchSpace => 'このスペースはもう存在しません。';

  @override
  String get problemNoSuchEmoji => 'この絵文字は存在しません。';

  @override
  String get problemNoSuchGuest => 'このゲストはもうオンラインではありません。';

  @override
  String get problemNoSuchPicture => 'この画像はもうありません。';

  @override
  String get problemNoSuchMessage => 'このメッセージはもうありません。';

  @override
  String get problemNoAvatar => 'アバターがありません。';

  @override
  String get problemNotBanned => 'このアカウントは BAN されていません。';

  @override
  String get problemDisplayNameLength => '名前は 1～32 文字です。';

  @override
  String get problemChannelNameLength => 'チャンネル名は 1～64 文字です。';

  @override
  String get problemSpaceNameLength => 'スペース名は 1～64 文字です。';

  @override
  String get problemEmojiNameInvalid => '絵文字名は a–z、0–9、_ を使った 2～32 文字です。';

  @override
  String get problemIconInvalid => 'アイコンは絵文字 1 つか :custom_emoji: です。';

  @override
  String get problemBrandingInvalid =>
      '名前は 40 文字まで、キャッチフレーズは 120 文字までで、制御文字は使えません。';

  @override
  String get problemChannelLimitInvalid => 'チャンネルの定員は 1～99 人、または無制限です。';

  @override
  String get problemBitrateInvalid => '音声のビットレートは 6～510 kbit/s にしてください。';

  @override
  String get problemPictureType => '画像は PNG、JPEG、WebP のいずれかにしてください。';

  @override
  String get problemAvatarTooLarge => '画像が 256 KB を超えています。';

  @override
  String get problemEmojiTooLarge => '画像が 128 KB を超えています。';

  @override
  String get problemChatPictureTooLarge => '画像は 20 MB までです。';

  @override
  String get problemPictureIdTaken => 'この画像はすでにあります。';

  @override
  String get problemChatFullOfPictures =>
      'このチャットの画像が上限に達しました。チャットが消去されるまで追加できません。';

  @override
  String get problemTooManyPictures => '画像が多すぎます。少しお待ちください。';

  @override
  String get problemManageNotPerRole => '管理権限はロールごとには付与できません。';

  @override
  String get problemOwnersHaveEveryPermission => 'オーナーと管理者は常にすべての権限を持っています。';

  @override
  String get problemOneOverridePerRole => 'ルールはロールごとに 1 つだけです。';

  @override
  String get problemWhitelistUnknownAccount => '許可リストに存在しないアカウントが含まれています。';

  @override
  String get problemGuestsNeverWhitelisted => 'ゲストは許可リストを通過できません。';

  @override
  String get problemPushSubscriptionInvalid => 'ブラウザーから送られた通知の登録情報が壊れています。';

  @override
  String get problemPushEndpointNotPublic => '通知先は公開された HTTPS アドレスである必要があります。';

  @override
  String get problemNotAllowedInChannel => 'このチャンネルではこの操作はできません。';

  @override
  String get problemMayNotEnter => 'このチャンネルには入れません。';

  @override
  String get problemTheyMayNotEnter => 'その人はこのチャンネルに入れません。';

  @override
  String get problemMayNotModerate => 'このチャンネルをモデレートする権限がありません。';

  @override
  String get problemCantModerateYourself => '自分自身をモデレートすることはできません。';

  @override
  String get problemModerateRank => '自分と同じかそれより上の人はモデレートできません。';

  @override
  String get problemBanRank => '自分と同じかそれより上の人は BAN できません。';

  @override
  String get problemRoleRank => '自分より下のロールを、自分より下の人にだけ付与できます。';

  @override
  String get problemOnlyAdminsManageServer => 'サーバーを管理できるのは、サーバーのオーナーと管理者だけです。';

  @override
  String get problemOnlyAdminsManageBans => 'BAN を管理できるのは、サーバーのオーナーと管理者だけです。';

  @override
  String get problemOnlyAdminsManageEmoji =>
      'カスタム絵文字を管理できるのは、サーバーのオーナーと管理者だけです。';

  @override
  String get problemOnlyAdminsManageSpaces => 'スペースを管理できるのは、サーバーのオーナーと管理者だけです。';

  @override
  String get problemOnlyAdminsChooseChannelOwners =>
      'チャンネルのオーナーを決められるのは、サーバーのオーナーと管理者だけです。';

  @override
  String get problemOnlyAdminsChooseSpaceOwners =>
      'スペースのオーナーを決められるのは、サーバーのオーナーと管理者だけです。';

  @override
  String get problemOnlySpaceManagersManageSpace =>
      'このスペースを管理できるのは、管理者とスペースのオーナーだけです。';

  @override
  String get problemOnlySpaceManagersCreateChannels =>
      'チャンネルを作成できるのは、管理者と、自分のスペース内でのスペースオーナーだけです。';

  @override
  String get problemMoveIntoOwnSpace => 'チャンネルは自分が管理するスペースにのみ移動できます。';

  @override
  String get problemOnlyModeratorsInvite => '招待を作成できるのは、このチャンネルをモデレートできる人だけです。';

  @override
  String get problemGuestsCantCreateChannels => 'ゲストはチャンネルを作成できません。';

  @override
  String get problemGuestsCantInvite => 'ゲストは招待できません。';

  @override
  String get problemGuestsCantBan => 'ゲストは BAN できません。';

  @override
  String get problemGuestsCantGetNotifications => 'ゲストは通知を受け取れません。';

  @override
  String get problemGuestsHaveNoAvatar => 'ゲストにはアバターがありません。';

  @override
  String get problemNotYourDevice => 'それはあなたのデバイスではありません。';

  @override
  String get problemDeviceOfAnotherAccount => 'このデバイスは別のアカウントのものです。';

  @override
  String get problemOwnMessagesOnly => '削除できるのは自分のメッセージだけです。';

  @override
  String get problemChannelFull => 'このチャンネルは満員です。';

  @override
  String get problemInviteUsed => 'この招待はもう使えません。新しい招待を頼んでください。';

  @override
  String get problemTooManyInvites => '有効な招待が多すぎます。いくつか取り消すか、期限切れになるまでお待ちください。';

  @override
  String get problemInviteUntilInvalid => '招待の期限は、今から 30 日以内で指定してください。';

  @override
  String get problemNoSuchInvite => 'この招待はもうありません。';

  @override
  String get problemInviteRevoked => '参加に使った招待が取り消されました。';

  @override
  String get problemJoinChannelFirst => '先にチャンネルに参加してください。';

  @override
  String get problemNotInVoice => 'ボイスチャンネルに参加していません。';

  @override
  String get problemNotInThatChannel => 'そのチャンネルに参加していません。';

  @override
  String get problemPersonNotInYourChannel => 'その人はあなたのチャンネルにいません。';

  @override
  String get problemPersonNotInCall => 'その人はこのチャンネルの通話にいません。';

  @override
  String get problemMoveUnsupported => 'その人のアプリは移動に対応していません。先にアップデートが必要です。';

  @override
  String get problemDeviceNotInChannel => 'そのデバイスはチャンネルにいません。';

  @override
  String get problemDeviceNotOnline => 'そのデバイスはオンラインでないか、入室できません。';

  @override
  String get problemVoiceNotConfigured => 'このサーバーでは音声が設定されていません。';

  @override
  String get problemSummonNeedsAccount => '呼び出すにはアカウントでサインインしてください。';

  @override
  String get problemCantSummonYourself => '自分自身は呼び出せません。';

  @override
  String get problemAlreadyHere => 'その人はすでにここにいます。';

  @override
  String get problemSummonsOff => 'その人は呼び出しをオフにしています。';

  @override
  String get problemSummonedRecently => '5 分以内にすでに呼び出しています。';

  @override
  String get problemMessageLength => 'メッセージは 1～2000 文字です。';

  @override
  String get problemUploadPictureFirst => '画像がアップロードされませんでした。';

  @override
  String get problemPictureNotAccepted => 'このチャットではこの画像を受け付けられません。';

  @override
  String get problemChatHasNoKey => 'このチャットにはまだ鍵がありません。';

  @override
  String get problemNobodyHasChatKey => 'オンラインの人は誰もこのチャットの鍵を持っていません。';

  @override
  String get problemNotCurrentChatKey => 'それはチャットの現在の鍵ではありません。';

  @override
  String get problemChatKeyChanged => 'チャットの鍵が変わりました。もう一度お試しください。';

  @override
  String get problemEnvelopesForAnotherKey => '鍵は別のチャット鍵向けに封印されていました。';

  @override
  String get problemSealForYourself => '自分用にも鍵を封印してください。';

  @override
  String get problemSealDeviceCount => '鍵は 1～1000 台のデバイス向けに封印できます。';

  @override
  String get problemNoLongerAllowed => 'このチャンネルへのアクセス権がなくなりました。';

  @override
  String get problemJoinedElsewhere => '別のデバイスから参加しました。';

  @override
  String problemKickedBy(String by) {
    return '$by さんがあなたをチャンネルから退出させました。';
  }

  @override
  String problemGuestRemovedBy(String by) {
    return '$by さんがあなたを退出させました。あなたのアドレスからのゲストは 1 日ブロックされます。';
  }

  @override
  String get problemBannedFromServer => 'このサーバーから BAN されています。';

  @override
  String get problemGuestSignInClosedByAdmin => '管理者がゲストのサインインを停止しました。';

  @override
  String get problemHelloFirst => '接続の準備ができていませんでした。ページを再読み込みしてください。';

  @override
  String get problemUnreadableCommand =>
      'サーバーがリクエストを読み取れませんでした。ページを再読み込みしてください。';

  @override
  String get problemUnsupportedProtocol =>
      'この Wisetalk はサーバーに対してバージョンが古すぎます。ページを再読み込みしてください。';

  @override
  String get problemSlowDown => '少しペースを落としてください。';

  @override
  String get problemTooManyCommands => '一度に操作が多すぎます。少しペースを落としてください。';

  @override
  String get problemGone => 'それはもうありません。';

  @override
  String get problemInternal => 'サーバーで問題が発生しました。';

  @override
  String get problemTooLarge => '大きすぎて送信できません。';

  @override
  String get problemUnavailable => 'サーバーが応答していません。1 分後にもう一度お試しください。';

  @override
  String get secretsUnavailable =>
      'Wisetalk がシステムのパスワード保管場所を開けません。サーバーと鍵はそこに保存されています。ロックを解除するかデバイスを再起動してから、もう一度お試しください。';

  @override
  String get signOutFailed =>
      'まだサインアウトできていません。Wisetalk がサーバーに接続できず、システムのパスワード保管場所も開けません。接続を確認するか保管場所のロックを解除してから、もう一度お試しください。';

  @override
  String get gamesSpy => 'スパイ';

  @override
  String get gamesSpyAbout =>
      'スパイ以外は全員が同じ言葉を持っています。スパイは知っているふりをして、無実の人を有罪にさせようとします。';

  @override
  String get gamesMafia => 'マフィア';

  @override
  String get gamesMafiaAbout => '夜はマフィアが犠牲者を選び、昼は全員で話し合ってマフィアを投票で探します。';

  @override
  String get gamesWhoAmI => '私は誰？';

  @override
  String get gamesWhoAmIAbout =>
      '自分以外のキャラクターが見えます。「はい」か「いいえ」で答えられる質問で、自分が誰かを当てます。';

  @override
  String get gamesStart => 'ゲームを始める…';

  @override
  String get gamesEnd => 'ゲームを終える';

  @override
  String get gamesEndTitle => 'ゲームを終えますか？';

  @override
  String get gamesEndMessage => 'このラウンドは全員その場で終わり、勝者は決まりません。';

  @override
  String gamesPlayedHere(String game) {
    return 'ゲーム中：$game';
  }

  @override
  String get gamesHushed => 'ゲームの間、マイクはオフのままです';

  @override
  String gamesTable(String game) {
    return 'テーブル：$game';
  }

  @override
  String gamesRound(int count) {
    return 'ラウンド $count';
  }

  @override
  String get gamesWatching => '観戦中です。カードはラウンドが終わるまで秘密です。次のラウンドから席に着けます。';

  @override
  String gamesTimeLeft(String time) {
    return '残り時間：$time';
  }

  @override
  String get gamesTenSeconds => '残り 10 秒';

  @override
  String gamesVotedBy(String names) {
    return '投票した人：$names';
  }

  @override
  String get gamesCardYours => 'あなたのカード';

  @override
  String get gamesCardPeek => '長押しでのぞく、タップで裏返す';

  @override
  String get gamesCardCover => 'タップで伏せる';

  @override
  String get gamesCardSharing => '画面を共有中です。カードがほかの人に見えるかもしれません';

  @override
  String get gamesSeatYou => 'あなた';

  @override
  String get gamesSeatSeated => '着席中';

  @override
  String get gamesSeatWatching => '観戦中';

  @override
  String get gamesSeatDropped => '接続が切れました。席は 1 分間取っておきます';

  @override
  String get gamesSeatGone => 'ゲームを抜けました';

  @override
  String get gamesLobbyReady => '人数はそろいました。いつでも始められます。';

  @override
  String get gamesLobbyWait => '開始を待っています。';

  @override
  String get gamesLobbyStart => '始める';

  @override
  String get gamesLobbySitDown => '席に着く';

  @override
  String get gamesLobbyGetUp => '席を立つ';

  @override
  String get gamesLobbySitHere => 'ここに座る';

  @override
  String get gamesLobbyFree => '空席';

  @override
  String get gamesLobbyFull => '満席です。';

  @override
  String get gamesLobbyChange => '変更…';

  @override
  String get gamesFactsCommissioner => '警察官あり';

  @override
  String get gamesFactsDoctor => '医者あり';

  @override
  String gamesFactsNight(String time) {
    return '夜は $time';
  }

  @override
  String get gamesFactsHush => '夜はマイクがオフ';

  @override
  String get gamesFactsDealPlayers => 'ほかの人のキャラクターを選び合う';

  @override
  String get gamesFactsDealRandom => 'キャラクターはランダム';

  @override
  String gamesFactsTurn(String time) {
    return '1 つの質問に $time';
  }

  @override
  String get gamesFactsNoLimit => '質問に時間制限なし';

  @override
  String get gamesPresetEverywhere => '全言語';

  @override
  String get gamesLaunchTitle => 'ゲームを始める';

  @override
  String get gamesLaunchChangeTitle => 'ゲームを変更';

  @override
  String get gamesLaunchWhich => 'ゲーム';

  @override
  String gamesLaunchPlayers(int min, int max) {
    return '$min～$max 人';
  }

  @override
  String gamesLaunchMinutes(int min, int max) {
    return '$min～$max 分';
  }

  @override
  String get gamesLaunchPreset => 'プリセット';

  @override
  String get gamesLaunchSearch => '検索';

  @override
  String get gamesLaunchNoMatch => '見つかりません。';

  @override
  String get gamesLaunchNoPresets => 'このゲームで使えるプリセットがありません。管理者が追加できます。';

  @override
  String get gamesLaunchLoadFailed => 'プリセットを読み込めません。';

  @override
  String get gamesLaunchSettings => '設定';

  @override
  String get gamesLaunchOpen => 'テーブルを用意する';

  @override
  String get gamesLaunchChange => '変更';

  @override
  String get gamesSetupByPlayers => '人数による';

  @override
  String get gamesSetupMinutes => 'ヒント全体の時間';

  @override
  String get gamesSetupSpies => 'スパイの人数';

  @override
  String get gamesSetupSpiesDetail => '2 人にできるのは 7 人以上のときだけ';

  @override
  String get gamesSetupMafia => 'マフィアの人数';

  @override
  String get gamesSetupCommissioner => '警察官';

  @override
  String get gamesSetupCommissionerDetail => '毎晩 1 人を調べます';

  @override
  String get gamesSetupDoctor => '医者';

  @override
  String get gamesSetupDoctorDetail => '毎晩 1 人を守ります';

  @override
  String get gamesSetupWith => 'あり';

  @override
  String get gamesSetupWithout => 'なし';

  @override
  String get gamesSetupNight => '夜';

  @override
  String get gamesSetupDay => '昼';

  @override
  String get gamesSetupVote => '投票';

  @override
  String get gamesSetupHush => 'マイクをオフにする';

  @override
  String get gamesSetupHushDetail => '夜は全員、脱落した人は最後まで';

  @override
  String get gamesSetupDeal => 'キャラクターを選ぶ人';

  @override
  String get gamesSetupDealPlayers => 'プレイヤー同士';

  @override
  String get gamesSetupDealRandom => 'ランダム';

  @override
  String get gamesSetupOwnWords => '自由に書く';

  @override
  String get gamesSetupOwnWordsDetail => 'プリセットにない人物も書けます';

  @override
  String get gamesSetupTurn => '1 問の時間';

  @override
  String get gamesSetupNoLimit => '無制限';

  @override
  String get gamesMenuTitle => 'ゲームの操作';

  @override
  String get gamesMenuChange => 'ゲームを変更…';

  @override
  String get gamesMenuLeave => 'ゲームを抜ける';

  @override
  String get gamesMenuRemove => 'プレイヤーを外す';

  @override
  String get gamesResultsWinners => '勝者';

  @override
  String get gamesResultsAgain => 'もう一度';

  @override
  String get gamesResultsWait => '進行役が次のラウンドを始められます。';

  @override
  String get gamesRulesOpen => '遊び方';

  @override
  String gamesRulesTitle(String game) {
    return '$gameの遊び方';
  }

  @override
  String get gamesRulesSpy1 =>
      '投票でテーマを決めます。全員にそのテーマの同じ言葉のカードが配られ、スパイのカードにだけ言葉がありません。人数が多いとスパイは 2 人で、お互いを知りません。';

  @override
  String get gamesRulesSpy2 =>
      '順番に、言葉そのものは言わずに声でヒントを出します。あいまいすぎるとスパイだと疑われ、はっきりしすぎるとスパイに言葉がばれます。';

  @override
  String get gamesRulesSpy3 =>
      '全員がヒントを出し終わったら、1 ラウンドに 1 回、誰かを告発できます。時計が止まり、ほかの人が投票します。全員の賛成が必要ですが、スパイが 2 人なら 1 人までは反対してもかまいません。無実の人を有罪にすると、スパイの勝ちです。';

  @override
  String get gamesRulesSpy4 =>
      'スパイはいつでも言葉を言うこともできます。当たれば勝ち、外れれば負けです。時間が来たら最後の投票をし、スパイを外せばスパイの勝ちです。';

  @override
  String get gamesRulesMafia1 =>
      '全員に秘密の役が配られます。マフィアは仲間を知っていますが、市民は自分のことしか知りません。';

  @override
  String get gamesRulesMafia2 =>
      '夜、マフィアは犠牲者を選び、警察官は誰かを調べ、医者は誰かを守ります。市民も怪しい人をタップするので、動きで正体はばれません。最初の夜は誰も死にません。';

  @override
  String get gamesRulesMafia3 =>
      '昼は全員で話し合い、誰を追放するか投票します。同数ならもう一度だけ投票し、それでも同数なら誰も追放されません。追放された人は、カードを見せるかどうかを自分で決めます。';

  @override
  String get gamesRulesMafia4 =>
      'マフィアが一人もいなくなれば市民の勝ち、マフィアの人数がほかの全員と同じになればマフィアの勝ちです。';

  @override
  String get gamesRulesWhoAmI1 => '全員がキャラクターの書かれた紙を付けています。自分の紙だけは見えません。';

  @override
  String get gamesRulesWhoAmI2 =>
      '自分の番に、「はい」か「いいえ」で答えられる質問を声に出してします。ほかの人は答えをタップします。「いいえ」が多くない限り、続けて質問できます。';

  @override
  String get gamesRulesWhoAmI3 =>
      'わかったと思ったら答えましょう。正解なら自分の紙を見て順位が決まります。間違えると番が移ります。';

  @override
  String get gamesRulesWhoAmI4 =>
      '最初に当てた人の勝ちです。最後に残った人は、あと 3 問質問でき、そのあと全員の紙を公開します。';

  @override
  String gamesCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'キャラクター $count 人',
    );
    return '$_temp0';
  }

  @override
  String gamesLobbyMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと $count 人必要です。',
    );
    return '$_temp0';
  }

  @override
  String gamesLobbySeated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 人が着席中',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsSpies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'スパイ $count 人',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsMafia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'マフィア $count 人',
    );
    return '$_temp0';
  }

  @override
  String gamesSeatWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ラウンド勝利',
    );
    return '$_temp0';
  }

  @override
  String get problemGameTextInvalid => '60文字以内の1行で書いてください。';

  @override
  String get gamesNewer => 'このゲームはお使いのアプリより新しいものです。遊ぶにはアプリを更新してください。';

  @override
  String get problemNoSuchPreset => 'このプリセットはもうサーバーにありません。';

  @override
  String get problemPresetBuiltIn => 'これはサーバー内蔵のプリセットです。オフにすることだけができます。';

  @override
  String problemPresetInvalid(String path, String detail) {
    return 'プリセットが正しくありません: $path $detail';
  }

  @override
  String get problemTooManyPresets => 'このサーバーのプリセットは上限に達しています。先にどれかを削除してください。';

  @override
  String get problemOnlyManagersRunGames => 'ゲームを進行できるのは、チャンネルを管理している人だけです。';

  @override
  String get problemGameOff => 'このゲームは、このサーバーではオフになっています。';

  @override
  String get problemNoGame => 'このチャンネルではゲームをしていません。';

  @override
  String get problemGameAlreadyOpen => 'このチャンネルではすでにゲームをしています。';

  @override
  String get problemGameSetupInvalid => 'この設定ではゲームを始められません。';

  @override
  String problemGameNeedsPlayers(int min) {
    return '人数が足りません。このゲームには少なくとも $min 人必要です。';
  }

  @override
  String problemGameFull(int max) {
    return '満席です。このゲームは $max 人までです。';
  }

  @override
  String get problemNotAPlayer => 'あなたは観戦中です。';

  @override
  String get problemNotNow => 'ゲームのこの場面ではできません。';

  @override
  String gamesMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分',
    );
    return '$_temp0';
  }

  @override
  String gamesSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 秒',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsHints(String time) {
    return 'ヒントの時間：$time';
  }

  @override
  String gamesFactsHint(String time) {
    return '1 つのヒントに $time';
  }

  @override
  String get gamesFactsWords => '全員が言葉の一覧を見られます';

  @override
  String get gamesLaunchThemeVote => 'テーマはテーブルで投票して決めます。';

  @override
  String get gamesSetupHint => '1 つのヒントの時間';

  @override
  String get gamesSetupWords => 'すべての言葉を見せる';

  @override
  String get gamesSetupWordsDetail => '全員がテーマの一覧を見られます。スパイに有利です';

  @override
  String get gamesSpyDossier => 'あなたの調査ファイル';

  @override
  String gamesSpyTheme(String theme) {
    return 'テーマ：$theme';
  }

  @override
  String get gamesSpyCardSpy => 'あなたはスパイです';

  @override
  String get gamesSpyCardSpyHint =>
      '順番が来たら、テーマに合いそうなことをぼかして言いましょう。無実の人を有罪にさせるか、言葉を当てます。';

  @override
  String gamesSpyCardSaid(String word) {
    return 'あなたの言葉：$word。';
  }

  @override
  String get gamesSpyTurnYours => 'あなたの番です：ヒントをどうぞ';

  @override
  String get gamesSpyTurnHow => '言葉そのものは言わずに、声でヒントを出しましょう。言葉がなければ、はったりで。';

  @override
  String gamesSpyTurnOther(String name) {
    return '$name さんがヒントを出します';
  }

  @override
  String gamesSpyTurnNext(String name) {
    return '次：$name さん';
  }

  @override
  String get gamesSpyTurnYouNext => '次はあなたの番です。ヒントを考えておきましょう。';

  @override
  String get gamesSpyTurnSaid => '言いました';

  @override
  String get gamesSpyTurnPass => '次の人へ回す';

  @override
  String get gamesSpyNotesTitle => '誰が何と言ったか';

  @override
  String get gamesSpyNotesPrivate => 'メモはあなたにしか見えません。';

  @override
  String gamesSpyNotesOf(String name) {
    return '$name さんについてのメモ';
  }

  @override
  String get gamesSpyNotesPlaceholder => 'どんなヒント？';

  @override
  String get gamesSpyWordsTitle => 'テーマの言葉';

  @override
  String get gamesSpyWordsHint => '言葉をタップすると線で消せます。印はあなたにしか見えません。';

  @override
  String get gamesSpyThemesTitle => 'テーマに投票';

  @override
  String get gamesSpyThemesHint => '遊びたいテーマをタップしてください。開始までは変更できます。';

  @override
  String get gamesSpyThemesSit => 'テーブルに着いている人が投票します。';

  @override
  String get gamesSpyThemesDefault => '既定';

  @override
  String get gamesSpyThemesNone => '誰も投票しなければこのテーマです';

  @override
  String get gamesSpyThemesLeads => '現在トップ';

  @override
  String gamesSpyThemesLeader(String theme) {
    return '「$theme」がトップです。';
  }

  @override
  String get gamesSpyThemesTie => '同数：くじで決まります';

  @override
  String get gamesSpyAccuseOpen => '告発する…';

  @override
  String get gamesSpyAccuseEarly => '告発できるのは、全員がヒントを出し終わってからです。';

  @override
  String get gamesSpyAccuseOnce => '告発は 1 ラウンドに 1 回だけできます。';

  @override
  String get gamesSpyAccuseUsed => 'このラウンドの告発はもう使いました。';

  @override
  String get gamesSpyAccuseTitle => '誰を告発しますか？';

  @override
  String get gamesSpyAccuseDetail => '相手をタップすると時計が止まり、ほかの人が投票します。';

  @override
  String gamesSpyAccusationTitle(String suspect) {
    return '$suspect さんはスパイ？';
  }

  @override
  String gamesSpyAccusationBy(String by) {
    return '告発したのは $by さんです。';
  }

  @override
  String get gamesSpyAccusationAll => '全員の賛成が必要です。';

  @override
  String get gamesSpyAccusationButOne => '反対は 1 人までです。';

  @override
  String gamesSpyAccusationYou(String by) {
    return '$by さんに告発されました';
  }

  @override
  String get gamesSpyAccusationDefend => 'ほかの人が投票している間に、声で弁明しましょう。';

  @override
  String gamesSpyAccusationYours(String suspect) {
    return '$suspect さんを告発しました';
  }

  @override
  String get gamesSpyAccusationConvince => 'あなたの票は入っています。ほかの人を説得しましょう。';

  @override
  String gamesSpyAccusationStopped(String time) {
    return '時計は残り $time で止まっています';
  }

  @override
  String get gamesSpyAccusationChoice => 'あなたの票';

  @override
  String get gamesSpyAccusationYes => 'スパイだと思う';

  @override
  String get gamesSpyAccusationNo => '違うと思う';

  @override
  String gamesSpyAccusationFailed(String suspect) {
    return '$suspect さんへの票が足りませんでした。ヒントを続けます。';
  }

  @override
  String get gamesSpyGuessOpen => '言葉を当てる…';

  @override
  String get gamesSpyVotesTitle => '投票した人';

  @override
  String get gamesSpyVotesIn => '投票済み';

  @override
  String get gamesSpyVotesWaiting => '未投票';

  @override
  String get gamesSpyLastTap => '写真をタップしてください。最多票の人が有罪になり、同数ならスパイは逃げ切ります。';

  @override
  String get gamesSpyLastVoted => '投票しました。全員が投票するまで変更できます。';

  @override
  String get gamesSpyLastWatch =>
      '全員が 1 人ずつ疑わしい人を選びます。最多票の人が有罪になり、同数ならスパイは逃げ切ります。';

  @override
  String get gamesSpyGuessTitle => '言葉を当てる';

  @override
  String get gamesSpyGuessLabel => '言葉';

  @override
  String get gamesSpyGuessSpy => 'これでラウンドは終わります。正解ならスパイの勝ち、不正解ならほかの全員の勝ちです。';

  @override
  String get gamesSpyGuessOthers =>
      'これはスパイだけができます。あなたが押しても何も起きません。画面からスパイがばれないよう、全員にこのボタンがあります。';

  @override
  String get gamesSpyGuessAction => '答える';

  @override
  String gamesSpyJudgeTitle(String name) {
    return '$name さんがスパイです。正解にしますか？';
  }

  @override
  String get gamesSpyJudgeDetail =>
      '答えを自分のカードの言葉と比べてください。言葉を持っている人の票だけが数えられます。';

  @override
  String get gamesSpyJudgeWatch => 'プレイヤーが答えと言葉を見比べています。';

  @override
  String get gamesSpyJudgeMine => 'ほかの人が判定中です';

  @override
  String get gamesSpyJudgeMineDetail => 'あなたの答えが言葉と合っているか、投票しています。';

  @override
  String get gamesSpyJudgeYes => '正解';

  @override
  String get gamesSpyJudgeNo => '不正解';

  @override
  String get gamesSpyTagAccuse => '告発';

  @override
  String get gamesSpyTagVote => '投票';

  @override
  String get gamesSpyTagSuspect => '容疑者';

  @override
  String get gamesSpyTagSpy => 'スパイ';

  @override
  String get gamesSpyEndCaught => 'スパイを捕まえました';

  @override
  String get gamesSpyEndCalledOff => 'ラウンドは中止です';

  @override
  String gamesSpyEndConvicted(String player) {
    return '$player さんへの投票は正解でした。';
  }

  @override
  String gamesSpyEndInnocent(String player) {
    return '$player さんに票が集まりましたが、スパイではありませんでした。';
  }

  @override
  String gamesSpyEndGuessed(String player, String guess) {
    return '$player さんが言葉を当てました：$guess。';
  }

  @override
  String gamesSpyEndWrong(String player, String guess) {
    return '$player さんは言葉を外しました：$guess。';
  }

  @override
  String get gamesSpyEndNoVerdict => '最後の投票では 1 人に絞れませんでした。';

  @override
  String get gamesSpyEndTooFew => 'スパイが抜けたか、人数が足りなくなりました。勝者はいません。';

  @override
  String get gamesSpyEndWord => '言葉';

  @override
  String get gamesSpyStampSolved => '解決';

  @override
  String get gamesSpyStampUnsolved => '未解決';

  @override
  String get gamesSpyStampCalledOff => '中止';

  @override
  String get gamesSpySealed => '封印されたファイル';

  @override
  String get gamesSkipVote => '投票へ進む';

  @override
  String get gamesSkipNight => '夜にする';

  @override
  String get gamesSkipWord => '最後の言葉を終える';

  @override
  String get gamesSkipQuestions => '質問を始める';

  @override
  String get gamesSkipQuestion => 'この質問を終える';

  @override
  String get gamesSkipTitle => '今すぐ先へ進みますか？';

  @override
  String get gamesSkipMessage => '残り時間にかかわらず、この段階は全員その場で終わります。';

  @override
  String get gamesSetupTheme => '誰も投票しないときのテーマ';

  @override
  String get gamesSpyUntilVote => '最後の投票まで';

  @override
  String gamesWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '言葉 $count 個',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyAmong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'この中にスパイが $count 人',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyLastTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '時間切れ。スパイは誰？',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyEndAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'スパイの勝ちです',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyEndSpies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'スパイ',
    );
    return '$_temp0';
  }

  @override
  String get gamesMafiaRoleCivilian => '市民';

  @override
  String get gamesMafiaRoleMafia => 'マフィア';

  @override
  String get gamesMafiaRoleCommissioner => '警察官';

  @override
  String get gamesMafiaRoleDoctor => '医者';

  @override
  String gamesMafiaRoleIs(String role) {
    return '役：$role';
  }

  @override
  String get gamesMafiaRoleSecret => '役は最後まで秘密です。';

  @override
  String get gamesMafiaAboutCivilian => '昼のうちにマフィアを見つけ、投票で追放しましょう。';

  @override
  String get gamesMafiaAboutMafia => '夜は犠牲者を選び、昼は市民のふりをしましょう。';

  @override
  String get gamesMafiaAboutCommissioner => '毎晩 1 人を調べます。結果は手帳に書かれます。';

  @override
  String get gamesMafiaAboutDoctor => '毎晩 1 人を守ります。自分でもかまいませんが、同じ人を続けては守れません。';

  @override
  String get gamesMafiaCardsTitle => 'カードが配られました';

  @override
  String get gamesMafiaCardsDetail =>
      'ほかの人に見られないように自分のカードを確認してください。全員の準備ができると夜になります。';

  @override
  String get gamesMafiaCardsWatch => '全員がカードを確認しています。準備ができると夜になります。';

  @override
  String get gamesMafiaCardsReady => '準備完了';

  @override
  String get gamesMafiaCardsDeck => 'このラウンドの役';

  @override
  String get gamesMafiaReady => '準備完了';

  @override
  String get gamesMafiaWaiting => 'ほかの人を待っています。';

  @override
  String gamesMafiaNightTitle(int day) {
    return '$day 日目の夜';
  }

  @override
  String get gamesMafiaNightAsleep => '町は眠っています。ろうそくが燃えつきると朝が来ます。';

  @override
  String get gamesMafiaNightMafia => '今夜、町から誰が消えますか？';

  @override
  String get gamesMafiaNightMafiaTeam => '今夜、町から誰が消えますか？仲間の印は互いに見え、多い方に決まります。';

  @override
  String get gamesMafiaNightCommissioner => '今夜は誰を調べますか？朝になると手帳に結果が書かれます。';

  @override
  String get gamesMafiaNightDoctor => '今夜は誰を守りますか？';

  @override
  String get gamesMafiaNightCivilian => '誰が怪しいですか？結果には影響しませんが、動いている人を隠せます。';

  @override
  String gamesMafiaNightMeetTeam(String names) {
    return '仲間：$names。最初の夜は誰も死にません。誰かに印を付けて作戦を決めましょう。';
  }

  @override
  String get gamesMafiaNightMeetAlone =>
      'マフィアはあなただけです。最初の夜は誰も死にません。誰にでも印を付けてください。';

  @override
  String get gamesMafiaNightMeetDoctor =>
      '最初の夜は誰も危険ではありません。正体がばれないよう、誰でもいいのでタップしてください。';

  @override
  String get gamesMafiaNightPrivate =>
      '画面を共有しているので、今夜の役目はカードに書いてあります。誰も見ていないときにめくってください。';

  @override
  String get gamesMafiaChange => '時間切れになるまで選び直せます。';

  @override
  String get gamesMafiaTagTeam => '仲間';

  @override
  String get gamesMafiaTagLastNight => '昨夜';

  @override
  String get gamesMafiaDayWaking => '町が目を覚まします';

  @override
  String gamesMafiaDayTitle(int day) {
    return '$day 日目の昼';
  }

  @override
  String get gamesMafiaDayTalk => '話し合いましょう。準備のできた人が集まると投票が始まります。';

  @override
  String get gamesMafiaDayCheck => '調べた結果は手帳にあります。カードをめくると読めます。';

  @override
  String get gamesMafiaDayReady => '投票に進む';

  @override
  String gamesMafiaDayCount(int count, int needed) {
    return '準備完了：$count 人（$needed 人必要）';
  }

  @override
  String get gamesMafiaPaperName => '朝刊';

  @override
  String gamesMafiaPaperKilled(String name) {
    return '$name さんは目を覚ましませんでした';
  }

  @override
  String get gamesMafiaPaperYou => 'あなたは目を覚ましませんでした';

  @override
  String get gamesMafiaPaperQuiet => '全員が目を覚ましました';

  @override
  String get gamesMafiaPaperQuietWhy => '犠牲者はいません。理由は書かれていません。';

  @override
  String get gamesMafiaPaperFirst => 'マフィアが顔を合わせました。次の夜からは誰も安全ではありません。';

  @override
  String get gamesMafiaVoteTitle => '誰を町から追放しますか？';

  @override
  String get gamesMafiaVoteDetail => '開票まで、誰が誰に入れたかは見えません。';

  @override
  String get gamesMafiaVoteAgain => '同数です。もう一度投票します';

  @override
  String gamesMafiaVoteAmong(String names) {
    return '対象は $names だけです。また同数なら誰も追放されません。';
  }

  @override
  String get gamesMafiaVoteNobody => '誰も追放しない';

  @override
  String get gamesMafiaVoteVoted => '投票済み';

  @override
  String gamesMafiaVoteCount(int count, int all) {
    return '投票済み：$count／$all';
  }

  @override
  String get gamesMafiaVerdictCounting => '開票しています';

  @override
  String get gamesMafiaVerdictOpen => '1 枚ずつ開きます。';

  @override
  String gamesMafiaVerdictOut(String name) {
    return '$name さんが町を去ります';
  }

  @override
  String get gamesMafiaVerdictYou => 'あなたは町を去ります';

  @override
  String get gamesMafiaVerdictWord => '最後のひと言です。話を聞きましょう。';

  @override
  String get gamesMafiaVerdictYourWord => '最後の言葉をどうぞ。ろうそくが燃えつきるまでです。';

  @override
  String get gamesMafiaVerdictNobody => '誰も追放されません';

  @override
  String get gamesMafiaVerdictTie => '同数でした。';

  @override
  String get gamesMafiaVerdictMost => '「誰も追放しない」が最多でした。';

  @override
  String get gamesMafiaVerdictNone => '誰も投票しませんでした。';

  @override
  String get gamesMafiaFallKilled => '夜に襲われた';

  @override
  String get gamesMafiaFallVotedOut => '投票で追放';

  @override
  String get gamesMafiaFallLeft => 'ゲームを抜けました';

  @override
  String get gamesMafiaFallenYou => 'あなたは脱落しました。最後まで見守りましょう。生存者の役は終わるまで秘密です。';

  @override
  String get gamesMafiaHushNight => '朝までマイクはオフです。';

  @override
  String get gamesMafiaHushFallen => 'ラウンドが終わるまでマイクはオフです。';

  @override
  String gamesMafiaNotesWith(String names) {
    return '仲間：$names';
  }

  @override
  String get gamesMafiaNotesAlone => '仲間はいません。';

  @override
  String get gamesMafiaNotesEmpty => 'まだ誰も調べていません。';

  @override
  String get gamesMafiaNotesNotMafia => 'マフィアではない';

  @override
  String gamesMafiaNotesLastNight(String name) {
    return '昨夜は $name さんを守りました。今夜は別の人にしてください。';
  }

  @override
  String get gamesMafiaEndTown => '市民の勝ち';

  @override
  String get gamesMafiaEndTownWhy => 'マフィアはもういません。';

  @override
  String get gamesMafiaEndHidden => 'マフィアの勝ち';

  @override
  String get gamesMafiaEndHiddenWhy => 'マフィアの人数がほかの全員と並びました。町は彼らのものです。';

  @override
  String get gamesMafiaEndNobody => '勝者なし';

  @override
  String get gamesMafiaEndNobodyWhy => '3 日続けて誰も脱落しませんでした。';

  @override
  String get gamesMafiaEndRoles => '全員の役';

  @override
  String get gamesMafiaEndStory => 'ふり返り';

  @override
  String get gamesMafiaEndChecks => 'あなたの手帳';

  @override
  String get gamesMafiaStoryMet => 'マフィアが顔を合わせ、朝は全員が目を覚ましました。';

  @override
  String get gamesMafiaStoryQuietNight => '全員が目を覚ましました。';

  @override
  String get gamesMafiaStoryQuietDay => '誰も追放されませんでした。';

  @override
  String gamesMafiaStoryKilled(String name) {
    return '$name さんは目を覚ましませんでした。';
  }

  @override
  String gamesMafiaStoryVotedOut(String name) {
    return '投票で $name さんが追放されました。';
  }

  @override
  String gamesMafiaStoryLeft(String name) {
    return '$name さんがゲームを抜けました。';
  }

  @override
  String gamesMafiaRevealCard(String name) {
    return '$name さんのカード';
  }

  @override
  String get gamesMafiaRevealAsk => 'カードを見せますか？';

  @override
  String get gamesMafiaRevealShow => '見せる';

  @override
  String get gamesMafiaRevealHide => '見せない';

  @override
  String get gamesMafiaRevealSilence => '選ばなければ、伏せたままです。';

  @override
  String gamesMafiaRevealChoosing(String name) {
    return '$name さんがカードを見せるか考えています。';
  }

  @override
  String get gamesMafiaHushLeft => 'ラウンドを抜けました。終わるまでマイクはオフです。';

  @override
  String get gamesWhoAnswerYes => 'はい';

  @override
  String get gamesWhoAnswerNo => 'いいえ';

  @override
  String get gamesWhoAnswerUnsure => 'どちらとも';

  @override
  String get gamesWhoAnswerYours => 'あなたの答え';

  @override
  String get gamesWhoReady => '準備完了';

  @override
  String gamesWhoReadyCount(int count, int all) {
    return '準備完了：$count / $all';
  }

  @override
  String get gamesWhoOthers => 'ほかの人';

  @override
  String get gamesWhoRoster => '誰が誰';

  @override
  String gamesWhoPlace(int place) {
    return '$place 位';
  }

  @override
  String gamesWhoStreak(int count) {
    return '$count 問連続';
  }

  @override
  String get gamesWhoGaveUp => 'あきらめました';

  @override
  String get gamesWhoGiveUp => 'あきらめる';

  @override
  String get gamesWhoGiveUpTitle => 'あきらめますか？';

  @override
  String get gamesWhoGiveUpMessage =>
      '自分の紙を見て、そのあとはほかの人の質問に答えるだけになります。このラウンドの順位は付きません。';

  @override
  String get gamesWhoPass => 'パス';

  @override
  String get gamesWhoSharing => '画面を共有しているので、紙は折りたたまれています。開くと全員に見えます。';

  @override
  String gamesWhoNoteOf(String name) {
    return '$name さんの紙';
  }

  @override
  String get gamesWhoNoteMine => 'あなたには見えません';

  @override
  String get gamesWhoNoteFolded => '折りたたまれています';

  @override
  String get gamesWhoNoteMineWhy => 'この紙はあなた以外の全員に見えています。みんなに質問しましょう。';

  @override
  String get gamesWhoNoteCovered =>
      '観戦中なので、ラウンドが終わるまで紙は折りたたまれています。うっかりヒントを出さないためです。';

  @override
  String gamesWhoPickTitle(String name) {
    return '$name さんは誰？';
  }

  @override
  String gamesWhoPickDetail(String name) {
    return 'キャラクターを選んで紙を貼りましょう。$name さん以外の全員に見えます。';
  }

  @override
  String get gamesWhoPickSearch => 'キャラクターを探す';

  @override
  String get gamesWhoPickSurprise => 'おまかせ';

  @override
  String get gamesWhoPickIdeas => '3 つの候補';

  @override
  String get gamesWhoPickNone => 'その名前のキャラクターはいません。';

  @override
  String gamesWhoPickWords(String text) {
    return '「$text」と書く';
  }

  @override
  String get gamesWhoPickWordsDetail => 'リストにない、自分の言葉';

  @override
  String get gamesWhoPickStick => '貼る';

  @override
  String get gamesWhoPickLoadFailed => 'キャラクターを読み込めません。';

  @override
  String gamesWhoPickedTitle(String name) {
    return '$name さんに紙を貼りました';
  }

  @override
  String get gamesWhoPickedDetail => '全員の準備ができるまで変更できます。誰かがあなたの分も選んでいます。';

  @override
  String get gamesWhoPickedChange => '選び直す';

  @override
  String get gamesWhoWaitTitle => '紙に書いているところです';

  @override
  String get gamesWhoWaitDetail => 'それぞれが別の人のキャラクターを選んでいます。全員の紙が貼られたら質問が始まります。';

  @override
  String get gamesWhoTurnMine => 'あなたの番です。声に出して質問しましょう';

  @override
  String get gamesWhoTurnMineDetail => '「はい」か「いいえ」で答えられることを聞きましょう。';

  @override
  String get gamesWhoTurnYes => '答えは「はい」。続けて質問しましょう。';

  @override
  String get gamesWhoTurnUnsure => 'どちらとも言えないようです。別のことを聞きましょう。';

  @override
  String gamesWhoTurnOther(String name) {
    return '$name さんの質問';
  }

  @override
  String get gamesWhoTurnListen => '質問を聞いて答えましょう。';

  @override
  String get gamesWhoTurnAnswered => '全員が答えるまで変更できます。';

  @override
  String get gamesWhoTurnWatch => 'プレイヤーが答えます。';

  @override
  String get gamesWhoGuessOpen => '自分が誰かわかった';

  @override
  String get gamesWhoGuessTitle => 'あなたは誰？';

  @override
  String get gamesWhoGuessDetail => '間違えると番が移ります。';

  @override
  String get gamesWhoGuessSearch => 'あなたの答え';

  @override
  String gamesWhoGuessWords(String text) {
    return '「$text」と答える';
  }

  @override
  String get gamesWhoGuessWordsDetail => 'リストにないので、正解かどうかはほかの人が決めます。';

  @override
  String get gamesWhoGuessKnown => '正解かどうかはすぐにわかります。';

  @override
  String get gamesWhoGuessSay => 'これが私';

  @override
  String get gamesWhoJudgeTitle => '正解にしますか？';

  @override
  String gamesWhoJudgeDetail(String name) {
    return '$name さんは別の言い方をしました。紙と比べてください。';
  }

  @override
  String get gamesWhoJudgeWatch => 'プレイヤーが紙と見比べています。';

  @override
  String get gamesWhoJudgeMine => 'ほかの人が判定中です';

  @override
  String get gamesWhoJudgeMineDetail => 'あなたの答えが紙と合っているか、投票しています。';

  @override
  String get gamesWhoJudgeYes => '正解';

  @override
  String get gamesWhoJudgeNo => '不正解';

  @override
  String get gamesWhoJudgeVoted => '投票済み';

  @override
  String gamesWhoRevealSays(String guess) {
    return '私は$guess';
  }

  @override
  String gamesWhoRevealRight(String name, int place) {
    return '$name さんが $place 位です';
  }

  @override
  String gamesWhoRevealRightMine(int place) {
    return 'そのとおり。あなたは $place 位です';
  }

  @override
  String gamesWhoRevealWrong(String name) {
    return 'はずれ。$name さんはまだ探し中です';
  }

  @override
  String get gamesWhoRevealWrongMine => '違いました。番が移ります。';

  @override
  String gamesWhoRevealNo(String name) {
    return '$name さんへの答えは「いいえ」';
  }

  @override
  String get gamesWhoRevealNoMine => '答えは「いいえ」。番が移ります。';

  @override
  String gamesWhoRevealGaveUp(String name) {
    return '$name さんはあきらめました';
  }

  @override
  String get gamesWhoRevealGaveUpMine => 'これがあなたでした';

  @override
  String get gamesWhoNotebookTitle => '私のノート';

  @override
  String get gamesWhoNotebookOnly => 'あなただけに見えます';

  @override
  String get gamesWhoNotebookNow => '何を質問していますか？';

  @override
  String get gamesWhoNotebookUnnamed => '何を質問しましたか？';

  @override
  String gamesWhoNotebookNot(String guess) {
    return '$guessではない';
  }

  @override
  String get gamesWhoNotebookEmpty => 'あなたの質問への答えがここに残ります。';

  @override
  String gamesWhoEndFirst(String name) {
    return '最初に当てたのは $name さん';
  }

  @override
  String get gamesWhoEndFirstMine => 'あなたが最初に当てました';

  @override
  String get gamesWhoEndNobody => '誰も当てられませんでした';

  @override
  String gamesWhoEndYou(String name) {
    return 'あなたの紙に書かれていたのは：$name。';
  }

  @override
  String get gamesWhoEndNotGuessed => '当てられず';

  @override
  String gamesWhoSharingPick(String name) {
    return '画面を共有しているので、選んだキャラクターが $name さんにも見えます。';
  }

  @override
  String gamesWhoQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '質問 $count 回',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '残り $count 問です。',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoEndAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '質問 $count 回で',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoPickFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件',
    );
    return '$_temp0';
  }

  @override
  String get gamesLeaveTitle => 'ゲームを抜けますか？';

  @override
  String get gamesLeaveMessage => 'このラウンドには戻れません。';

  @override
  String gamesRemoveTitle(String name) {
    return '$name さんを外しますか？';
  }

  @override
  String get gamesRemoveMessage => 'このラウンドには戻れなくなります。';

  @override
  String get gamesRemoveAction => '外す';

  @override
  String gamesLobbyStanding(String names) {
    return 'まだ席に着いていない人: $names';
  }
}
