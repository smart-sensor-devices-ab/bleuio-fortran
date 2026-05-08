module hibouair_decoder
  use, intrinsic :: iso_fortran_env, only: output_unit
  implicit none

  type :: hibouair_sensor
    integer :: beacon_nr = 0
    integer :: board_type = 0
    integer :: sensor_id = 0
    integer :: als_noise = 0
    integer :: co2 = 0
    real :: pressure = 0.0
    real :: temperature = 0.0
    real :: humidity = 0.0
    real :: pm1 = 0.0
    real :: pm25 = 0.0
    real :: pm10 = 0.0
  end type

contains
  function hex_to_bytes(hex, bytes) result(ok)
    character(len=*), intent(in) :: hex
    integer, allocatable, intent(out) :: bytes(:)
    logical :: ok

    integer :: clean_len, i, out_i, hi, lo
    character(len=:), allocatable :: clean

    ok = .false.
    clean_len = 0
    allocate(character(len=len_trim(hex)) :: clean)
    clean = ''

    do i = 1, len_trim(hex)
      if (hex(i:i) /= ' ') then
        clean_len = clean_len + 1
        clean(clean_len:clean_len) = hex(i:i)
      end if
    end do

    if (clean_len <= 0 .or. mod(clean_len, 2) /= 0) return

    allocate(bytes(0:(clean_len / 2) - 1))
    do out_i = 0, size(bytes) - 1
      hi = hex_digit(clean((out_i * 2) + 1:(out_i * 2) + 1))
      lo = hex_digit(clean((out_i * 2) + 2:(out_i * 2) + 2))
      if (hi < 0 .or. lo < 0) return
      bytes(out_i) = hi * 16 + lo
    end do

    ok = .true.
  end function

  function parse_hibouair(hex, sensor) result(ok)
    character(len=*), intent(in) :: hex
    type(hibouair_sensor), intent(out) :: sensor
    logical :: ok

    integer, allocatable :: bytes(:)
    integer :: bar_raw, temp_raw, hum_raw, pm1_raw, pm25_raw, pm10_raw, co2_raw

    ok = .false.
    sensor = hibouair_sensor()

    if (.not. hex_to_bytes(hex, bytes)) return
    if (ubound(bytes, 1) < 29) return

    sensor%beacon_nr = bytes(7)
    if (sensor%beacon_nr /= 5) return

    sensor%board_type = bytes(8)
    sensor%sensor_id = ishft(bytes(9), 16) + ishft(bytes(10), 8) + bytes(11)
    sensor%als_noise = read_u16_le(bytes, 12)

    bar_raw = read_u16_le(bytes, 14)
    temp_raw = read_i16_le(bytes, 16)
    hum_raw = read_u16_le(bytes, 18)
    pm1_raw = read_u16_le(bytes, 22)
    pm25_raw = read_u16_le(bytes, 24)
    pm10_raw = read_u16_le(bytes, 26)
    co2_raw = read_u16_le(bytes, 28)

    sensor%pressure = real(bar_raw) / 10.0
    sensor%temperature = real(temp_raw) / 10.0
    sensor%humidity = real(hum_raw) / 10.0
    sensor%pm1 = real(pm1_raw) / 10.0
    sensor%pm25 = real(pm25_raw) / 10.0
    sensor%pm10 = real(pm10_raw) / 10.0
    sensor%co2 = ior(ishft(iand(co2_raw, int(z'00ff')), 8), ishft(iand(co2_raw, int(z'ff00')), -8))

    ok = .true.
  end function

  subroutine print_sensor(sensor)
    type(hibouair_sensor), intent(in) :: sensor
    integer :: display_als_noise

    display_als_noise = sensor%als_noise
    write(*,*)
    write(*,'(A,Z6.6)') '  Sensor ID: ', sensor%sensor_id

    if (sensor%board_type == int(z'09')) then
      display_als_noise = swap_u16(sensor%als_noise)
      write(*,'(A,I0,A)') '      Noise: ', display_als_noise, ' dB'
    else
      write(*,'(A,I0,A)') '      Light: ', display_als_noise, ' Lux'
    end if

    write(*,'(A,F6.1,A)') '   Pressure: ', sensor%pressure, ' hPA'
    write(*,'(A,F6.1,A)') 'Temperature: ', sensor%temperature, ' C'
    write(*,'(A,F6.1,A)') '   Humidity: ', sensor%humidity, ' %rh'

    if (sensor%board_type == int(z'03')) then
      write(*,'(A,F6.1,A)') '     PM 1.0: ', sensor%pm1, ' ug/m3'
      write(*,'(A,F6.1,A)') '     PM 2.5: ', sensor%pm25, ' ug/m3'
      write(*,'(A,F6.1,A)') '      PM 10: ', sensor%pm10, ' ug/m3'
    end if

    write(*,'(A,I0,A)') '        CO2: ', sensor%co2, ' ppm'
    flush(output_unit)
  end subroutine

  function read_u16_le(bytes, offset) result(value)
    integer, intent(in) :: bytes(0:)
    integer, intent(in) :: offset
    integer :: value

    value = bytes(offset) + ishft(bytes(offset + 1), 8)
  end function

  function read_i16_le(bytes, offset) result(value)
    integer, intent(in) :: bytes(0:)
    integer, intent(in) :: offset
    integer :: value

    value = read_u16_le(bytes, offset)
    if (value >= 32768) value = value - 65536
  end function

  function swap_u16(value) result(swapped)
    integer, intent(in) :: value
    integer :: swapped

    swapped = ior(ishft(iand(value, int(z'00ff')), 8), ishft(iand(value, int(z'ff00')), -8))
  end function

  function hex_digit(ch) result(value)
    character(len=1), intent(in) :: ch
    integer :: value
    integer :: code

    code = iachar(ch)
    select case (code)
    case (iachar('0'):iachar('9'))
      value = code - iachar('0')
    case (iachar('A'):iachar('F'))
      value = code - iachar('A') + 10
    case (iachar('a'):iachar('f'))
      value = code - iachar('a') + 10
    case default
      value = -1
    end select
  end function
end module hibouair_decoder
