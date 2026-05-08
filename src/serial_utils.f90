module serial_utils
  use, intrinsic :: iso_c_binding
  use libserialport_bindings
  implicit none

  integer(c_int), parameter :: BLEUIO_VID = int(z'2dcf', c_int)
  integer(c_int), parameter :: BLEUIO_PID = int(z'6002', c_int)

contains
  function c_string_to_fortran(cstr) result(text)
    type(c_ptr), value :: cstr
    character(len=256) :: text
    character(kind=c_char), pointer :: chars(:)
    integer :: i

    text = ''
    if (.not. c_associated(cstr)) return

    call c_f_pointer(cstr, chars, [256])
    do i = 1, 256
      if (chars(i) == c_null_char) exit
      text(i:i) = chars(i)
    end do
  end function

  function find_bleuio_port(port, port_name) result(ok)
    type(c_ptr), intent(out) :: port
    character(len=*), intent(out) :: port_name
    logical :: ok

    type(c_ptr) :: list
    type(c_ptr), pointer :: ports(:)
    integer(c_int) :: rc, vid, pid
    integer :: i

    ok = .false.
    port = c_null_ptr
    port_name = ''
    list = c_null_ptr

    rc = sp_list_ports(list)
    if (rc /= SP_OK .or. .not. c_associated(list)) return

    call c_f_pointer(list, ports, [256])
    do i = 1, 256
      if (.not. c_associated(ports(i))) exit

      vid = 0_c_int
      pid = 0_c_int
      rc = sp_get_port_usb_vid_pid(ports(i), vid, pid)
      if (rc == SP_OK .and. vid == BLEUIO_VID .and. pid == BLEUIO_PID) then
        rc = sp_copy_port(ports(i), port)
        if (rc == SP_OK .and. c_associated(port)) then
          port_name = trim(c_string_to_fortran(sp_get_port_name(port)))
          ok = .true.
        end if
        exit
      end if
    end do

    call sp_free_port_list(list)
  end function

  function open_and_configure(port) result(ok)
    type(c_ptr), value :: port
    logical :: ok

    ok = .false.
    if (sp_open(port, SP_MODE_READ_WRITE) /= SP_OK) return
    if (sp_set_baudrate(port, 115200_c_int) /= SP_OK) return
    if (sp_set_bits(port, 8_c_int) /= SP_OK) return
    if (sp_set_parity(port, SP_PARITY_NONE) /= SP_OK) return
    if (sp_set_stopbits(port, 1_c_int) /= SP_OK) return
    if (sp_set_flowcontrol(port, SP_FLOWCONTROL_NONE) /= SP_OK) return
    ok = .true.
  end function

  function write_all(port, text) result(ok)
    type(c_ptr), value :: port
    character(len=*), intent(in) :: text
    logical :: ok

    character(kind=c_char), allocatable, target :: bytes(:)
    integer :: i, n, sent, total

    n = len(text)
    ok = .false.
    if (n <= 0) then
      ok = .true.
      return
    end if

    allocate(bytes(n))
    do i = 1, n
      bytes(i) = text(i:i)
    end do

    total = 0
    do while (total < n)
      sent = sp_blocking_write(port, c_loc(bytes(total + 1)), int(n - total, c_size_t), 1000_c_int)
      if (sent <= 0) exit
      total = total + sent
    end do

    ok = (total == n)
  end function

  function read_line(port, line, timeout_ms) result(ok)
    type(c_ptr), value :: port
    character(len=*), intent(out) :: line
    integer, intent(in) :: timeout_ms
    logical :: ok

    character(kind=c_char), target :: ch(1)
    integer :: n, rc

    line = ''
    n = 0
    ok = .false.

    do
      rc = sp_blocking_read(port, c_loc(ch(1)), 1_c_size_t, int(timeout_ms, c_int))
      if (rc < 0) return
      if (rc == 0) return

      if (ch(1) == c_new_line) then
        ok = (n > 0)
        return
      else if (iachar(ch(1)) == 13) then
        cycle
      else if (n < len(line)) then
        n = n + 1
        line(n:n) = ch(1)
      end if
    end do
  end function

  subroutine discard_incoming_for(port, milliseconds)
    type(c_ptr), value :: port
    integer, intent(in) :: milliseconds

    character(kind=c_char), target :: buf(256)
    integer :: elapsed, rc

    elapsed = 0
    do while (elapsed < milliseconds)
      rc = sp_blocking_read(port, c_loc(buf(1)), int(size(buf), c_size_t), 50_c_int)
      elapsed = elapsed + 50
      if (rc < 0) exit
    end do
  end subroutine

  subroutine break_scan_and_quiesce(port)
    type(c_ptr), value :: port
    integer :: i

    do i = 1, 3
      call send_ctrl_c(port)
      call sleep_ms(150)
    end do
    call discard_incoming_for(port, 500)
    call ignore_result(sp_flush(port, SP_BUF_BOTH))
  end subroutine

  subroutine send_ctrl_c(port)
    type(c_ptr), value :: port
    character(kind=c_char), target :: ctrl_c(1)
    integer :: rc

    ctrl_c(1) = achar(3)
    rc = sp_blocking_write(port, c_loc(ctrl_c(1)), 1_c_size_t, 500_c_int)
    call ignore_result(rc)
    call ignore_result(sp_drain(port))
  end subroutine

  subroutine sleep_ms(milliseconds)
    integer, intent(in) :: milliseconds

    integer :: start, now, rate, target_ticks

    call system_clock(start, rate)
    target_ticks = max(1, milliseconds * rate / 1000)
    do
      call system_clock(now)
      if (now - start >= target_ticks) exit
    end do
  end subroutine

  subroutine close_bleuio(port)
    type(c_ptr), intent(inout) :: port

    if (.not. c_associated(port)) return
    call send_ctrl_c(port)
    call ignore_logical(write_all(port, 'ATR' // achar(13)))
    call sleep_ms(200)
    call ignore_result(sp_close(port))
    call sp_free_port(port)
    port = c_null_ptr
  end subroutine

  subroutine ignore_result(rc)
    integer(c_int), intent(in) :: rc
    if (rc == huge(rc)) return
  end subroutine

  subroutine ignore_logical(value)
    logical, intent(in) :: value
    if (value) return
  end subroutine
end module serial_utils
