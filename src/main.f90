module app_signal
  use, intrinsic :: iso_c_binding
  implicit none

  integer(c_int), parameter :: SIGINT = 2_c_int
  logical :: stop_requested = .false.

  interface
    function c_signal(signum, handler) bind(C, name="signal")
      import :: c_int, c_funptr
      integer(c_int), value :: signum
      type(c_funptr), value :: handler
      type(c_funptr) :: c_signal
    end function
  end interface

contains
  subroutine install_sigint_handler()
    type(c_funptr) :: old_handler

    old_handler = c_signal(SIGINT, c_funloc(handle_sigint))
  end subroutine

  subroutine handle_sigint(signum) bind(C)
    integer(c_int), value :: signum

    if (signum /= SIGINT) return
    stop_requested = .true.
  end subroutine
end module app_signal

program bleuio_fortran_scanner
  use, intrinsic :: iso_c_binding
  use libserialport_bindings
  use serial_utils
  use bleuio_commands
  use simple_json
  use hibouair_decoder
  use app_signal
  implicit none

  type(c_ptr) :: port
  character(len=256) :: port_name
  character(len=1024) :: line
  character(len=512) :: data_hex
  type(hibouair_sensor) :: sensor
  integer :: idle_count

  port = c_null_ptr
  idle_count = 0
  call install_sigint_handler()

  print *, 'BleuIO Fortran HibouAir Scanner'
  print *, '--------------------------------'
  print *, 'Searching for BleuIO dongle...'

  if (.not. find_bleuio_port(port, port_name)) then
    print *, 'No BleuIO dongle found with VID 0x2dcf and PID 0x6002.'
    stop 1
  end if

  print *, 'Connected: ', trim(port_name)

  if (.not. open_and_configure(port)) then
    print *, 'Failed to open or configure the serial port.'
    call close_bleuio(port)
    stop 1
  end if

  call break_scan_and_quiesce(port)
  if (.not. prepare_bleuio(port)) then
    print *, 'Failed to prepare the BleuIO dongle.'
    call close_bleuio(port)
    stop 1
  end if

  if (.not. send_find_scan_data(port)) then
    print *, 'Failed to start scanning.'
    call close_bleuio(port)
    stop 1
  end if

  do while (.not. stop_requested)
    if (read_line(port, line, 1000)) then
      idle_count = 0
      if (has_sf_zero(line)) then
        if (extract_data_value(line, data_hex)) then
          if (parse_hibouair(trim(data_hex), sensor)) then
            call print_sensor(sensor)
          end if
        end if
      end if
    else
      idle_count = idle_count + 1
      if (idle_count >= 5) then
        call ignore_logical(send_find_scan_data(port))
        idle_count = 0
      end if
    end if
  end do

  call close_bleuio(port)

contains
  function prepare_bleuio(port) result(ok)
    type(c_ptr), value :: port
    logical :: ok

    ok = .false.
    if (.not. send_atv0(port)) return
    call discard_incoming_for(port, 200)
    if (.not. send_ate0(port)) return
    call discard_incoming_for(port, 200)
    if (.not. send_atv1(port)) return
    call discard_incoming_for(port, 200)
    ok = .true.
  end function
end program bleuio_fortran_scanner
