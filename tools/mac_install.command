#!/bin/bash
# 핑거에러 설치 (맥용) — 다시 실행하면 7일 연장
BASE="https://fingererror-app.pages.dev"
DIR="$HOME/Downloads/FingerError"
mkdir -p "$DIR" && cd "$DIR" || exit 1
SKIP=""

# ---------- 큰 글씨 안내 창 (JXA) ----------
cat > "$DIR/guide.js" <<'JS'
ObjC.import('Cocoa');
function label(str, size, color) {
  var f = $.NSTextField.wrappingLabelWithString(str);
  f.font = $.NSFont.systemFontOfSize(size);
  if (color) f.textColor = color;
  f.preferredMaxLayoutWidth = 580;
  f.setFrameSize($.NSMakeSize(580, f.fittingSize.height));
  return f;
}
function box(views) {
  var h = 0; views.forEach(function (v) { h += v.frame.size.height + 14; });
  var c = $.NSView.alloc.initWithFrame($.NSMakeRect(0, 0, 580, h));
  var y = h;
  views.forEach(function (v) { y -= v.frame.size.height; v.setFrameOrigin($.NSMakePoint(0, y)); y -= 14; c.addSubview(v); });
  return c;
}
function alertWith(title, view, buttons) {
  var a = $.NSAlert.alloc.init;
  a.messageText = title;
  a.informativeText = '';
  a.accessoryView = view;
  buttons.forEach(function (b) { a.addButtonWithTitle(b); });
  a.window.level = 3;
  if (TEST) { console.log('[창] ' + title); return 0; }
  $.NSApplication.sharedApplication.activateIgnoringOtherApps(true);
  return a.runModal - 1000;   // 0 = 첫 번째 버튼
}
function clip(s) {
  var pb = $.NSPasteboard.generalPasteboard;
  pb.clearContents; pb.setStringForType(s, $.NSPasteboardTypeString);
}
// 검사용: FE_TEST=1 이면 창을 만들기만 하고 띄우지 않음 (자동 검사에서 멈추지 않게)
var _t = $.NSProcessInfo.processInfo.environment.objectForKey('FE_TEST');
var TEST = !(_t.isNil());
var GREEN = $.NSColor.colorWithSRGBRedGreenBlueAlpha(0.27, 0.43, 0.18, 1);

function run(argv) {
  var mode = argv[0], text = argv[1] || '';
  var app = $.NSApplication.sharedApplication;
  app.setActivationPolicy(0);
  var dir = $.NSHomeDirectory().js + '/Downloads/FingerError';
  var idFile = dir + '/appleid.txt';
  var ipa = dir + '/FingerError.ipa';

  if (mode === 'msg') {
    alertWith('핑거에러 설치', box([label(text.split('|').join('\n'), 20)]), ['확인']);
    return '';
  }
  if (mode === 'input') {
    var old = '';
    try { old = $.NSString.stringWithContentsOfFileEncodingError(idFile, $.NSUTF8StringEncoding, null).js.trim(); } catch (e) {}
    var tf = $.NSTextField.alloc.initWithFrame($.NSMakeRect(0, 0, 580, 40));
    tf.font = $.NSFont.systemFontOfSize(22); tf.stringValue = old;
    var v = box([label('튜토리얼에 내 아이디로 보여 주고, 넣을 때 자동으로 복사해 둘게요.\n비밀번호는 저장하지 않아요.', 18), tf]);
    var a = $.NSAlert.alloc.init;
    a.messageText = '내 애플 ID(이메일)를 적어 주세요';
    a.accessoryView = v; a.addButtonWithTitle('확인');
    a.window.level = 3;
    a.window.initialFirstResponder = tf;
    if (TEST) { tf.stringValue = old || 'test@example.com'; console.log('[창] 애플 ID 입력'); }
    else { app.activateIgnoringOtherApps(true); a.runModal; }
    var id = tf.stringValue.js.trim();
    if (id) $(id).writeToFileAtomicallyEncodingError(idFile, true, $.NSUTF8StringEncoding, null);
    return id;
  }

  var id = '';
  try { id = $.NSString.stringWithContentsOfFileEncodingError(idFile, $.NSUTF8StringEncoding, null).js.trim(); } catch (e) {}
  var me = id || '내 애플 ID(이메일)';
  var steps;
  if (mode === 'install') {
    steps = [
      ['아이폰이 잡혔는지 확인', 'Sideloadly 창 맨 위 [iDevice] 칸에\n내 아이폰 이름이 보이나요?\n\n안 보이면\n- 케이블을 다시 꽂고\n- 아이폰 잠금을 풀고 [신뢰]를 눌러 주세요.\n잠시 기다리면 나타나요.', '맥은 아이튠즈가 필요 없어요. 처음 연결이면 Finder 왼쪽 [위치]에 아이폰이 보이고 [신뢰] 버튼이 나올 수 있어요.', ''],
      ['앱 파일 넣기', 'Sideloadly 왼쪽의 [IPA] 그림을 클릭하세요.\n\n파일 고르는 창이 뜨면\ncommand + shift + G → command + V → Enter → [열기]\n(앱 파일 위치가 이미 복사돼 있어요)\n\nIPA 그림 아래 <none>이\nFingerError.ipa로 바뀌면 성공!', '같이 열린 Finder 창에서 FingerError.ipa를 IPA 그림 위로 끌어다 놓아도 돼요.', ipa],
      ['애플 ID 넣기', '[Apple ID] 칸을 클릭하고 command + V 하세요.\n\n' + me + '\n\n(이 아이디가 이미 복사돼 있어요)\n두 번째부터는 ▼를 눌러 목록에서 고르기만 하면 돼요.', '', id],
      ['Start 누르기', '[Start]를 누르세요.\n\n1. 비밀번호 창 → 평소 아이폰 애플 ID 비밀번호\n   (처음 한 번만 물어봐요)\n2. 아이폰에 인증 코드 6자리가 오면 입력', '비밀번호 오류(-22406)가 나오면 비밀번호를 확인하고 10분 뒤에 다시 [Start]를 누르세요. 바로 여러 번 누르면 더 오래 막혀요.', ''],
      ['설치 완료 확인', 'Sideloadly 아래에 [Done]이 뜨고\n아이폰 홈 화면에 핑거에러 아이콘이 생기면 끝!\n\n[다음]을 누르면 아이폰 설정 튜토리얼로 넘어가요.', '', '']
    ];
  } else {
    steps = [
      ['개발자 신뢰 ① 메뉴 찾기', '아이폰 [설정] 앱(회색 톱니바퀴)을 여세요.\n\n1. 아래로 내려 [일반]을 누르세요.\n2. [일반] 화면을 맨 아래 가까이까지 내리면\n   [VPN 및 기기 관리]가 있어요. 누르세요.', '[설정] 맨 위에 있는 [VPN] 메뉴가 아니에요. 꼭 [일반] 안쪽으로 들어가세요.', ''],
      ['개발자 신뢰 ② 신뢰 누르기', '[개발자 앱] 아래에\n' + me + '\n가 보여요.\n\n1. 그 이메일을 누르세요.\n2. 파란 글씨 ["' + me + '"을(를) 신뢰함]을 누르세요.\n3. 창이 뜨면 [신뢰]를 누르세요.', '[개발자 앱]이 안 보이면 Sideloadly 설치가 아직 안 끝난 거예요. Done이 떴는지 확인하세요.', ''],
      ['개발자 모드 ① 켜기', '[설정] 맨 처음 화면으로 돌아가세요.\n\n1. 아래로 내려 [개인정보 보호 및 보안]을 누르세요.\n2. 그 화면을 맨 아래까지 내리면\n   [보안] 칸에 [개발자 모드]가 있어요. 누르세요.\n3. 스위치를 켜세요.', '[개발자 모드]가 안 보이면 홈 화면의 핑거에러 앱을 한 번 눌러 보세요. 그 뒤에 메뉴가 생겨요.', ''],
      ['개발자 모드 ② 재시동', '1. [재시동] 창이 뜨면 [재시동]을 누르세요.\n2. 아이폰이 다시 켜지고 잠금을 풀면\n   [개발자 모드를 켜시겠습니까?]가 떠요.\n3. [켜기]를 누르고 아이폰 비밀번호를 넣으세요.', '이 과정은 처음 한 번만 하면 돼요. 7일 연장할 때는 다시 안 해도 돼요.', ''],
      ['핑거에러 앱 열기', '홈 화면에서 [핑거에러] 앱을 여세요.\n\n여기서 테마, 키캡 모양을 고르고\n[예측 단어], [키보드 전체 밀기]도\n원하면 켤 수 있어요.', '', ''],
      ['키보드 추가', '설정 → 일반 → 키보드 → 키보드\n→ 새로운 키보드 추가 → [핑거에러]\n\n추가된 [핑거에러]를 한 번 더 눌러\n[전체 접근 허용]을 켜면\n진동과 테마가 잘 맞춰져요.', '핑거에러는 인터넷을 쓰지 않아서 입력한 글이 폰 밖으로 나가지 않아요.', ''],
      ['써 보기', '카톡이나 메모를 열고\n키보드 왼쪽 아래 [지구본] 키를 꾹 눌러\n[핑거에러]를 고르세요.\n\n쓸수록 내 엄지 오타를 배워서 고쳐 줘요!', '', ''],
      ['7일마다 연장', '무료 애플 ID 규칙 때문에\n7일마다 앱이 멈춰요.\n\n그때는 바탕화면의\n[핑거에러 설치·7일 연장]을 더블클릭하고\nSideloadly에서 [Start]만 누르면 돼요.\n배운 오타 기록은 그대로 남아요.', '', '']
    ];
  }
  var i = 0;
  while (true) {
    var s = steps[i];
    if (s[3]) clip(s[3]);
    var views = [label((i + 1) + ' / ' + steps.length, 16, $.NSColor.systemOrangeColor), label(s[1], 21)];
    if (s[2]) views.push(label('💡 ' + s[2], 17, GREEN));
    var last = (i === steps.length - 1);
    var btns = [last ? '끝' : '다음 →'];
    if (i > 0) btns.push('← 이전');
    var r = alertWith(s[0], box(views), btns);
    if (r === 0) { if (last) break; i++; } else { i--; }
  }
  return '';
}
JS
G() { osascript -l JavaScript "$DIR/guide.js" "$@" 2>/dev/null; }
msg() { G msg "$1" >/dev/null; }

# 7일 연장용으로 바탕화면에 복사 (처음 한 번)
SELF="$0"
if [ -f "$SELF" ] && [ ! -f "$HOME/Desktop/핑거에러 설치·7일 연장.command" ]; then
  cp "$SELF" "$HOME/Desktop/핑거에러 설치·7일 연장.command" 2>/dev/null
  chmod +x "$HOME/Desktop/핑거에러 설치·7일 연장.command" 2>/dev/null
fi

[ -d /Applications/Sideloadly.app ] || msg "핑거에러 설치를 시작합니다.|맥 준비는 처음 한 번만 하면 됩니다.||중간에 맥 비밀번호를 물으면 입력하세요.|(입력해도 화면에 글자가 안 보이는 게 정상이에요)"

echo " [1/3] 핑거에러 앱 받는 중..."
if ! curl -sL --fail -o FingerError.ipa "$BASE/FingerError.ipa"; then
  msg "앱을 받지 못했습니다.|인터넷 연결을 확인하고 다시 실행해 주세요."; exit 1
fi

# 예전에 쓰던 AltServer가 있으면 먼저 끄고 지움 (Sideloadly와 충돌 방지)
if [ -d /Applications/AltServer.app ] || pgrep -x AltServer >/dev/null; then
  echo " 예전 AltServer 지우는 중..."
  killall AltServer 2>/dev/null
  sudo rm -rf /Applications/AltServer.app /Library/Mail/Bundles/AltPlugin.mailbundle 2>/dev/null
  rm -rf "$HOME/Library/Mail/Bundles/AltPlugin.mailbundle" 2>/dev/null
  msg "예전에 쓰던 AltServer를 맥에서 지웠어요.||아이폰에 [AltStore] 앱이 있으면 길게 눌러 [앱 삭제]해 주세요.|(이제 필요 없어요. 핑거에러는 지우지 마세요)"
fi

# 맥은 아이튠즈·iCloud 설치가 필요 없음 (맥 기본 기능으로 아이폰 연결)
SKIP="$SKIP|- 아이튠즈·iCloud: 맥은 필요 없어서 건너뜀"

echo " [2/3] Sideloadly 준비 중..."
if [ -d /Applications/Sideloadly.app ]; then
  echo "       이미 설치돼 있어서 건너뜀"
  SKIP="$SKIP|- Sideloadly: 이미 설치돼 있어서 설치 건너뜀"
else
  curl -sL --fail -o SideloadlySetup.dmg "https://sideloadly.io/SideloadlySetup.dmg"
  MNT=$(hdiutil attach -nobrowse -noautoopen SideloadlySetup.dmg 2>/dev/null | grep -o '/Volumes/.*' | head -n 1)
  APP=$(find "$MNT" -maxdepth 2 -name "Sideloadly*.app" 2>/dev/null | head -n 1)
  if [ -n "$APP" ]; then
    sudo cp -R "$APP" /Applications/Sideloadly.app
    sudo xattr -dr com.apple.quarantine /Applications/Sideloadly.app 2>/dev/null
  fi
  [ -n "$MNT" ] && hdiutil detach "$MNT" -quiet 2>/dev/null
  rm -f SideloadlySetup.dmg
  [ -d /Applications/Sideloadly.app ] || msg "Sideloadly를 자동으로 설치하지 못했어요.|sideloadly.io 에서 [Download for macOS]로 받아|응용 프로그램 폴더에 넣은 뒤 다시 실행해 주세요."
fi

echo " [3/3] 아이폰 연결 확인 중..."
isphone() { ioreg -p IOUSB -l 2>/dev/null | grep -qi "iphone"; }
if isphone; then
  echo "       아이폰이 이미 연결돼 있어서 연결 안내 건너뜀"
  SKIP="$SKIP|- 아이폰 연결 안내: 이미 연결돼 있어서 건너뜀"
else
  msg "아이폰을 USB 케이블로 맥에 꽂아 주세요.||1. 아이폰 잠금 풀기|2. [이 컴퓨터를 신뢰하겠습니까?] → [신뢰] → 비밀번호|3. 맥에 [액세서리 연결 허용?]이 뜨면 [허용]||다 했으면 [확인]"
  n=0
  until isphone || [ $n -ge 20 ]; do sleep 2; n=$((n+1)); done
  if ! isphone; then
    msg "아이폰이 아직 안 보여요. 그래도 계속 진행합니다.||- 케이블을 다시 꽂아 보세요.|- 충전만 되는 선이면 다른 선으로 바꿔 주세요.|- 아이폰 잠금을 풀고 [신뢰]를 눌러 주세요.||Sideloadly 맨 위 칸에 아이폰 이름이 안 나오면|선을 다시 꽂고 기다리면 나타나요."
  else
    echo " 아이폰 연결됨!"
  fi
fi

# 이미 돼 있어서 건너뛴 것들을 한 번에 알려 줌
[ -n "$SKIP" ] && msg "이미 돼 있거나 필요 없어서 건너뛴 것들이에요.$SKIP||나머지는 다 준비됐어요. [확인]을 누르면 Sideloadly가 열려요."

# 내 애플 ID (처음 한 번 적어 두면 튜토리얼에 나오고 자동 복사)
G input >/dev/null

# Sideloadly 켜고, 앱 파일이 선택된 Finder 창도 같이 열기
killall Sideloadly 2>/dev/null
open -a /Applications/Sideloadly.app 2>/dev/null
printf "%s" "$DIR/FingerError.ipa" | pbcopy
sleep 2
open -R "$DIR/FingerError.ipa"

G install
G phone
