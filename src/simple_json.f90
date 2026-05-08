module simple_json
  implicit none

contains
  function has_sf_zero(line) result(found)
    character(len=*), intent(in) :: line
    logical :: found

    found = index(line, '"SF":0') > 0
  end function

  function extract_data_value(line, data) result(ok)
    character(len=*), intent(in) :: line
    character(len=*), intent(out) :: data
    logical :: ok

    integer :: key_pos, start_pos, end_pos

    data = ''
    ok = .false.

    key_pos = index(line, '"data":"')
    if (key_pos == 0) return

    start_pos = key_pos + len('"data":"')
    end_pos = index(line(start_pos:), '"')
    if (end_pos == 0) return

    end_pos = start_pos + end_pos - 2
    if (end_pos < start_pos) return

    data = line(start_pos:min(end_pos, start_pos + len(data) - 1))
    ok = .true.
  end function
end module simple_json
