{.push header: "linux/input.h".}
type
  InputEvent* {.importc: "struct input_event".} = object
    kind* {.importc: "type".}: uint16
    code*: uint16
    value*: int32

let EV_SYN* {.importc.}: uint16
let EV_KEY* {.importc.}: uint16
let EV_ABS* {.importc.}: uint16
{.pop.}