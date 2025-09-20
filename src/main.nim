import std/[
  locks,
  os,
  osproc,
  streams,
  strformat,
  strutils,
]

import lv
import linuxinput
import anbernic



const
  SCREEN_WIDTH = 640
  SCREEN_HEIGHT = 480

var fd: File
var uiLock: Lock

proc readKb(indev: LvIndev, data: LvIndevData)
proc halInit()
proc app()
proc refreshAppCont() {.gcsafe.}

proc main(): int =
  lvInit()

  halInit()

  app()

  initLock(uiLock)
  while true:
    acquire(uiLock)
    lvTimerHandler()
    release(uiLock)
    sleep(5)
  deinitLock(uiLock)

proc halInit() =
  newLvGroup().setDefault
  newLinuxFbdev().setFile "/dev/fb0"

  fd = open "/dev/input/event1"

  let kb = newIndev()
  kb.setType TYPE_KEYPAD
  kb.setReadCb readKb
  kb.setGroup defaultLvGroup()

proc readKb(indev: LvIndev, data: LvIndevData) =
  var ev: InputEvent
  while (let bytes_read = fd.readBuffer(ev.addr, sizeof(InputEvent)); bytes_read > 0):
    if ev.kind == EV_SYN: continue
    data.key = 0
    if ev.kind == EV_KEY:
      let key = case ev.code
        of ANB_KEY_L1:
          KEY_PREV
        of ANB_KEY_SELECT, ANB_KEY_R1:
          KEY_NEXT
        of ANB_KEY_A:
          KEY_ENTER
        else:
          0
      data.key = key.uint32
    elif ev.kind == EV_ABS:
      let key = case ev.code
        of ANB_KEY_DX:
          if ev.value > 0: KEY_RIGHT
          elif ev.value < 0: KEY_LEFT
          else: 0
        of ANB_KEY_DY:
          if ev.value > 0: KEY_DOWN
          elif ev.value < 0: KEY_UP
          else: 0
        else: 0
      data.key = key.uint32
    if data.key != 0:
      data.state = if ev.value != 0: STATE_PRESSED else: STATE_RELEASED
    break

const IP_FN = "remote_ip.txt"

proc isValidIp(ip: string): bool =
  result = true
  let parts = ip.split(".")
  if parts.len != 4: return false
  for p in parts:
    if p.parseInt notin 0 .. 255: return false

proc loadIp(): string {.inline.} =
  if not fileExists(IP_FN): return
  let ip = readFile(IP_FN)
  if not isValidIp(ip): return
  ip

proc saveIp(ip: string) {.inline.} =
  writeFile(IP_FN, ip)

var screen: LvObj
var mainMenu: LvMenu
var remoteIpLabel: LvLabel
var pairLabel: LvLabel
var appCont: LvMenuCont

proc menuBack() =
  let backBtn = mainMenu.getMainHeaderBackButton
  backBtn.sendEvent EVENT_CLICKED

proc updateRemoteIpLabel() =
  var ip = loadIp()
  if ip.len == 0: ip = "not set."
  remoteIpLabel.setText &"Remote IP: {ip}"

proc updatePairLabel(line = "") =
  pairLabel.setText &"Pair: {line}"
  pairLabel.invalidate

proc onTextareaReady(e: LvEvent) =
  let ta = e.getTargetObj.LvTextArea
  let ip = ta.getText
  if ip.isValidIp: saveIp(ip)
  menuBack()
  updateRemoteIpLabel()
  refreshAppCont()

proc pairFunc(ip: string) {.thread.} =
  let p = startProcess(&"/usr/bin/moonlight pair {ip}",
    options = { poStdErrToStdOut, poUsePath, poEvalCommand }
  )
  let os = p.outputStream
  while not os.atEnd:
    let line = os.readLine
    echo line
    withLock(uiLock):
      updatePairLabel(line)
    if line.startsWith("Can't connect"): break
  p.close
  withLock(uiLock):
    refreshAppCont()

var pairThr: Thread[string]

proc onPair(e: LvEvent) =
  let ip = loadIp()
  if ip.len == 0:
    pairLabel.setText "Set IP first."
    return
  createThread(pairThr, pairFunc, ip)

proc stream(ip: string, app = "Desktop", fps = -1) =
  let cmd = &"""
/usr/bin/moonlight stream {ip} \
  -fps {fps} \
  -mapping /mnt/vendor/deep/ppsspp/assets/gamecontrollerdb.txt \
  -app "{app}" \
  -width {SCREEN_WIDTH} \
  -height {SCREEN_HEIGHT} \
  -quitappafter
"""
  echo cmd
  quit(execShellCmd(cmd))

proc onStreamApp(e: LvEvent) =
  let btn = e.getTargetObj.LvButton
  let label = btn.getChild(0).LvLabel
  let app = label.getText.strip
  stream(ip = loadIp(), app = app)

proc getApps(ip: string): seq[string] =
  let cmd = &"/usr/bin/moonlight list {ip}"
  for line in execProcess(cmd).splitLines:
    let p = line.find(". ")
    if p >= 0:
      result.add line[p + 2 .. ^1]

proc refreshAppCont() {.gcsafe.} =
  appCont.clean
  let ip = loadIp()
  if ip.len == 0: return

  let apps = getApps(ip)
  if apps.len == 0: return

  let appList = appCont.newList
  appList.setWidth SCREEN_WIDTH
  let g = defaultLvGroup()
  for appName in apps:
    var txt = " ".repeat(4) & appName
    let btn = appList.addButton txt
    btn.addEventCb onStreamApp, EVENT_CLICKED
    g.addObj btn



proc app() =
  let g = defaultLvGroup()

  screen = activeLvScreen()
  mainMenu = screen.newLvMenu
  mainMenu.setSize SCREEN_WIDTH, SCREEN_HEIGHT
  mainMenu.center

  let mainPage = mainMenu.newMenuPage
  mainMenu.setPage mainPage

  # remote IP
  var cont = mainPage.newMenuCont
  var label = cont.newLabel
  remoteIpLabel = label
  updateRemoteIpLabel()
  g.addObj cont

  # remote IP sub page
  let subPage = mainMenu.newMenuPage
  let ta = subPage.newTextArea
  ta.setSize 200, 40
  ta.setOneLine true
  ta.setText loadIp()
  ta.align ALIGN_CENTER, 0, -20
  ta.addEventCb onTextareaReady, EVENT_READY
  let kb = subPage.newKeyboard
  kb.setSize SCREEN_WIDTH, SCREEN_HEIGHT div 2
  kb.setMode MODE_NUMBER
  kb.setTextarea ta
  kb.align ALIGN_BOTTOM_MID, 0, 0
  mainMenu.setLoadPageEvent cont, subPage

  # pair
  cont = mainPage.newMenuCont
  pairLabel = cont.newLabel
  updatePairLabel()
  cont.addEventCb onPair, EVENT_CLICKED
  g.addObj cont

  # stream
  cont = mainPage.newMenuCont
  label = cont.newLabel
  label.setText "Stream. To exit: Start-Select-L1-R1"

  # stream apps
  appCont = mainPage.newMenuCont
  refreshAppCont()



when isMainModule:
  quit(main())
