{.passC: "-Ilvgl".}

const LVGL = "lvgl.h"

{.push header: LVGL.}
type
  LvAlign* {.importc: "lv_align_t".} = cint
let ALIGN_BOTTOM_MID* {.importc: "LV_ALIGN_BOTTOM_MID".}: LvAlign
let ALIGN_CENTER* {.importc: "LV_ALIGN_CENTER".}: LvAlign

type
  LvEventCode* {.importc: "lv_event_code_t".} = cint
let EVENT_ALL* {.importc: "LV_EVENT_ALL".}: LvEventCode
let EVENT_CLICKED* {.importc: "LV_EVENT_CLICKED".}: LvEventCode
let EVENT_READY* {.importc: "LV_EVENT_READY".}: LvEventCode

type
  LvIndevState* {.importc: "lv_indev_state_t".} = cint
let STATE_PRESSED* {.importc: "LV_INDEV_STATE_PRESSED".}: LvIndevState
let STATE_RELEASED* {.importc: "LV_INDEV_STATE_RELEASED".}: LvIndevState

type
  LvIndevType* {.importc: "lv_indev_type_t".} = cint
let TYPE_KEYPAD* {.importc: "LV_INDEV_TYPE_KEYPAD".}: LvIndevType

type
  LvKey* {.importc: "lv_key_t".} = cint
let KEY_DOWN* {.importc: "LV_KEY_DOWN".}: LvKey
let KEY_ENTER* {.importc: "LV_KEY_ENTER".}: LvKey
let KEY_LEFT* {.importc: "LV_KEY_LEFT".}: LvKey
let KEY_NEXT* {.importc: "LV_KEY_NEXT".}: LvKey
let KEY_PREV* {.importc: "LV_KEY_PREV".}: LvKey
let KEY_RIGHT* {.importc: "LV_KEY_RIGHT".}: LvKey
let KEY_UP* {.importc: "LV_KEY_UP".}: LvKey

type
  LvKeyboardMode* {.importc: "lv_keyboard_mode_t".} = cint
let MODE_NUMBER* {.importc: "LV_KEYBOARD_MODE_NUMBER".}: LvKeyboardMode

type
  LvResult* {.importc: "lv_result_t".} = cint
let RESULT_INVALID* {.importc: "LV_RESULT_INVALID".}: LvResult
let RESULT_OK* {.importc: "LV_RESULT_OK".}: LvResult
{.pop.}

{.push header: LVGL.}
type
  LvAsyncCb* {.importc: "lv_async_cb_t".} = pointer

  lv_display_t {.importc.} = object
  LvDisplay* = ptr lv_display_t

  lv_event_t {.importc.} = object
  LvEvent* = ptr lv_event_t

  LvEventCb* {.importc: "lv_event_cb_t".} = pointer

  lv_group_t {.importc.} = object
  LvGroup* = ptr lv_group_t

  lv_indev_data_t {.importc.} = object
    key*: uint32
    state*: LvIndevState
  LvIndevData* = ptr lv_indev_data_t

  lv_indev_t {.importc.} = object
  LvIndev* = ptr lv_indev_t

  lv_indev_read_cb_t {.importc.} = pointer

  lv_obj_t {.importc.} = object
  LvObj* = ptr lv_obj_t
{.pop.}

{.push importc, cdecl, varargs, header: LVGL.}
proc lv_async_call*(): LvResult

proc lv_event_get_target_obj(): LvObj
proc lv_event_get_user_data(): pointer

proc lv_group_create(): LvGroup
proc lv_group_add_obj()
proc lv_group_get_default(): LvGroup
proc lv_group_set_default()

proc lv_indev_create(): LvIndev
proc lv_indev_set_group()
proc lv_indev_set_read_cb()
proc lv_indev_set_type()

proc lv_init*()

proc lv_keyboard_create(): LvObj
proc lv_keyboard_set_mode()
proc lv_keyboard_set_textarea()

proc lv_label_create(): LvObj
proc lv_label_get_text(): cstring
proc lv_label_set_text()

proc lv_linux_fbdev_create(): LvDisplay
proc lv_linux_fbdev_set_file()

proc lv_list_add_button(): LvObj
proc lv_list_create(): LvObj

proc lv_menu_cont_create(): LvObj
proc lv_menu_create(): LvObj
proc lv_menu_get_main_header_back_button(): LvObj
proc lv_menu_page_create(): LvObj
proc lv_menu_set_load_page_event()
proc lv_menu_set_page()

proc lv_obj_add_event_cb()
proc lv_obj_align()
proc lv_obj_center()
proc lv_obj_clean()
proc lv_obj_get_child(): LvObj
proc lv_obj_invalidate()
proc lv_obj_send_event()
proc lv_obj_set_size()
proc lv_obj_set_width()

proc lv_screen_active(): LvObj

proc lv_textarea_create(): LvObj
proc lv_textarea_get_text(): cstring
proc lv_textarea_set_one_line()
proc lv_textarea_set_text()

proc lv_timer_handler*()
{.pop.}

{.push cdecl, header: LVGL.}
template lvAsync*(cb: LvAsyncCb, userData = cast[pointer](0)): LvResult =
  lv_async_call(cb, userData)

type LvButton* = distinct LvObj
type LvKeyboard* = distinct LvObj
type LvLabel* = distinct LvObj
type LvList* = distinct LvObj
type LvMenu* = distinct LvObj
type LvMenuPage* = distinct LvObj
type LvMenuCont* = distinct LvObj
type LvTextArea* = distinct LvObj

# Display
template newLinuxFbdev*(): LvDisplay =
  lv_linux_fbdev_create()
template setFile*(disp: LvDisplay, file: cstring) =
  lv_linux_fbdev_set_file(disp, file)

# Event
template getTargetObj*(e: LvEvent): LvObj =
  lv_event_get_target_obj(e)
template getUserData*(e: LvEvent): pointer =
  lv_event_get_user_data(e)

# Group
template newLvGroup*(): LvGroup =
  lv_group_create()
template addObj*(group: LvGroup, obj: untyped) =
  lv_group_add_obj(group, obj.LvObj)
template defaultLvGroup*(): LvGroup =
  lv_group_get_default()
template setDefault*(group: LvGroup) =
  lv_group_set_default(group)

# Input device
template newIndev*(): LvIndev =
  lv_indev_create()
template setGroup*(indev: LvIndev, group: LvGroup) =
  lv_indev_set_group(indev, group)
template setReadCb*(indev: LvIndev, read_cb: lv_indev_read_cb_t) =
  lv_indev_set_read_cb(indev, read_cb)
template setType*(indev: LvIndev, indev_type: LvIndevType) =
  lv_indev_set_type(indev, indev_type)

# Keyboard
template newKeyboard*(parent: untyped): LvKeyboard =
  lv_keyboard_create(parent.LvObj).LvKeyboard
template setMode*(kb: LvKeyboard, mode: LvKeyboardMode) =
  lv_keyboard_set_mode(kb, mode)
template setTextarea*(kb: LvKeyboard, ta: LvTextArea) =
  lv_keyboard_set_textarea(kb, ta)

# Label
template newLabel*(parent: untyped): LvLabel =
  lv_label_create(parent.LvObj).LvLabel
template getText*(label: LvLabel): string =
  $(lv_label_get_text(label))
template setText*(label: LvLabel, text = "") =
  lv_label_set_text(label, text.cstring)

# List
template newList*(parent: untyped): LvList =
  lv_list_create(parent.LvObj).LvList
template addButton*(list: LvList, txt: string, icon = cast[pointer](0)): LvButton =
  lv_list_add_button(list, icon, txt.cstring).LvButton

# Menu
template newLvMenu*(parent: LvObj): LvMenu =
  lv_menu_create(parent).LvMenu
template newMenuCont*(page: LvMenuPage): LvMenuCont =
  lv_menu_cont_create(page).LvMenuCont
template newMenuPage*(menu: LvMenu, title: string = ""): LvMenuPage =
  lv_menu_page_create(menu, title.cstring).LvMenuPage
template getMainHeaderBackButton*(menu: LvMenu): LvButton =
  lv_menu_get_main_header_back_button(menu).LvButton
template setLoadPageEvent*(menu: LvMenu, obj: untyped, page: LvMenuPage) =
  lv_menu_set_load_page_event(menu, obj.LvObj, page)
template setPage*(menu: LvMenu, page: LvMenuPage) =
  lv_menu_set_page(menu, page)

# Object
template activeLvScreen*(): LvObj = lv_screen_active()
template align*(obj: untyped, align: LvAlign, xofs, yofs: int) =
  lv_obj_align(obj.LvObj, align, xofs, yofs)
template addEventCb*(obj: untyped, cb: LvEventCb, filter = EVENT_ALL, data = cast[pointer](0)) =
  lv_obj_add_event_cb(obj.LvObj, cb, filter, data)
template center*(obj: untyped) =
  lv_obj_center(obj.LvObj)
template clean*(obj: untyped) =
  lv_obj_clean(obj.LvObj)
template getChild*(obj: untyped, idx: int): LvObj =
  lv_obj_get_child(obj, idx)
template invalidate*(obj: untyped) =
  lv_obj_invalidate(obj.LvObj)
template sendEvent*(obj: untyped, e: LvEventCode, data = cast[pointer](0)) =
  lv_obj_send_event(obj.LvObj, e, data)
template setSize*(obj: untyped, w, h: int) =
  lv_obj_set_size(obj.LvObj, w, h)
template setWidth*(obj: untyped, w: int) =
  lv_obj_set_width(obj.LvObj, w)

# Textarea
template newTextArea*(parent: untyped): LvTextArea =
  lv_textarea_create(parent.LvObj).LvTextArea
template getText*(ta: LvTextArea): string =
  $(lv_textarea_get_text(ta))
template setOneline*(ta: LvTextArea, en: bool) =
  lv_textarea_set_one_line(ta, en)
template setText*(ta: LvTextArea, text: string) =
  lv_textarea_set_text(ta, text.cstring)
{.pop}
