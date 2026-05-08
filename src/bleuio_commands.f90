module bleuio_commands
  use, intrinsic :: iso_c_binding
  use serial_utils, only: write_all
  implicit none

contains
  function send_atr(port) result(ok)
    type(c_ptr), value :: port
    logical :: ok
    ok = write_all(port, 'ATR' // achar(13))
  end function

  function send_ate0(port) result(ok)
    type(c_ptr), value :: port
    logical :: ok
    ok = write_all(port, 'ATE0' // achar(13))
  end function

  function send_atv0(port) result(ok)
    type(c_ptr), value :: port
    logical :: ok
    ok = write_all(port, 'ATV0' // achar(13))
  end function

  function send_atv1(port) result(ok)
    type(c_ptr), value :: port
    logical :: ok
    ok = write_all(port, 'ATV1' // achar(13))
  end function

  function send_find_scan_data(port) result(ok)
    type(c_ptr), value :: port
    logical :: ok
    ok = write_all(port, 'AT+FINDSCANDATA=FF5B07' // achar(13))
  end function
end module bleuio_commands
