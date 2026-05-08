module libserialport_bindings
  use, intrinsic :: iso_c_binding
  implicit none

  integer(c_int), parameter :: SP_OK = 0
  integer(c_int), parameter :: SP_MODE_READ_WRITE = 3
  integer(c_int), parameter :: SP_BUF_INPUT = 1
  integer(c_int), parameter :: SP_BUF_OUTPUT = 2
  integer(c_int), parameter :: SP_BUF_BOTH = 3
  integer(c_int), parameter :: SP_PARITY_NONE = 0
  integer(c_int), parameter :: SP_FLOWCONTROL_NONE = 0

  interface
    function sp_list_ports(list_ptr) bind(C, name="sp_list_ports")
      import :: c_int, c_ptr
      type(c_ptr) :: list_ptr
      integer(c_int) :: sp_list_ports
    end function

    subroutine sp_free_port_list(ports) bind(C, name="sp_free_port_list")
      import :: c_ptr
      type(c_ptr), value :: ports
    end subroutine

    function sp_copy_port(port, copy_ptr) bind(C, name="sp_copy_port")
      import :: c_int, c_ptr
      type(c_ptr), value :: port
      type(c_ptr) :: copy_ptr
      integer(c_int) :: sp_copy_port
    end function

    subroutine sp_free_port(port) bind(C, name="sp_free_port")
      import :: c_ptr
      type(c_ptr), value :: port
    end subroutine

    function sp_get_port_name(port) bind(C, name="sp_get_port_name")
      import :: c_ptr
      type(c_ptr), value :: port
      type(c_ptr) :: sp_get_port_name
    end function

    function sp_get_port_usb_vid_pid(port, usb_vid, usb_pid) bind(C, name="sp_get_port_usb_vid_pid")
      import :: c_int, c_ptr
      type(c_ptr), value :: port
      integer(c_int) :: usb_vid
      integer(c_int) :: usb_pid
      integer(c_int) :: sp_get_port_usb_vid_pid
    end function

    function sp_open(port, flags) bind(C, name="sp_open")
      import :: c_int, c_ptr
      type(c_ptr), value :: port
      integer(c_int), value :: flags
      integer(c_int) :: sp_open
    end function

    function sp_close(port) bind(C, name="sp_close")
      import :: c_int, c_ptr
      type(c_ptr), value :: port
      integer(c_int) :: sp_close
    end function

    function sp_set_baudrate(port, baudrate) bind(C, name="sp_set_baudrate")
      import :: c_int, c_ptr
      type(c_ptr), value :: port
      integer(c_int), value :: baudrate
      integer(c_int) :: sp_set_baudrate
    end function

    function sp_set_bits(port, bits) bind(C, name="sp_set_bits")
      import :: c_int, c_ptr
      type(c_ptr), value :: port
      integer(c_int), value :: bits
      integer(c_int) :: sp_set_bits
    end function

    function sp_set_parity(port, parity) bind(C, name="sp_set_parity")
      import :: c_int, c_ptr
      type(c_ptr), value :: port
      integer(c_int), value :: parity
      integer(c_int) :: sp_set_parity
    end function

    function sp_set_stopbits(port, stopbits) bind(C, name="sp_set_stopbits")
      import :: c_int, c_ptr
      type(c_ptr), value :: port
      integer(c_int), value :: stopbits
      integer(c_int) :: sp_set_stopbits
    end function

    function sp_set_flowcontrol(port, flowcontrol) bind(C, name="sp_set_flowcontrol")
      import :: c_int, c_ptr
      type(c_ptr), value :: port
      integer(c_int), value :: flowcontrol
      integer(c_int) :: sp_set_flowcontrol
    end function

    function sp_flush(port, buffers) bind(C, name="sp_flush")
      import :: c_int, c_ptr
      type(c_ptr), value :: port
      integer(c_int), value :: buffers
      integer(c_int) :: sp_flush
    end function

    function sp_drain(port) bind(C, name="sp_drain")
      import :: c_int, c_ptr
      type(c_ptr), value :: port
      integer(c_int) :: sp_drain
    end function

    function sp_blocking_read(port, buf, count, timeout_ms) bind(C, name="sp_blocking_read")
      import :: c_int, c_ptr, c_size_t
      type(c_ptr), value :: port
      type(c_ptr), value :: buf
      integer(c_size_t), value :: count
      integer(c_int), value :: timeout_ms
      integer(c_int) :: sp_blocking_read
    end function

    function sp_blocking_write(port, buf, count, timeout_ms) bind(C, name="sp_blocking_write")
      import :: c_int, c_ptr, c_size_t
      type(c_ptr), value :: port
      type(c_ptr), value :: buf
      integer(c_size_t), value :: count
      integer(c_int), value :: timeout_ms
      integer(c_int) :: sp_blocking_write
    end function

    function sp_nonblocking_read(port, buf, count) bind(C, name="sp_nonblocking_read")
      import :: c_int, c_ptr, c_size_t
      type(c_ptr), value :: port
      type(c_ptr), value :: buf
      integer(c_size_t), value :: count
      integer(c_int) :: sp_nonblocking_read
    end function
  end interface
end module libserialport_bindings
