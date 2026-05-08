# BleuIO Fortran HibouAir Scanner

This is a small macOS terminal example that uses a BleuIO USB dongle from
Fortran. It connects to the dongle through the serial port, sends BleuIO AT
commands, scans for nearby HibouAir BLE advertisements, decodes the advertising
data, and prints sensor values in the terminal.

The example works because BleuIO exposes BLE features through simple AT commands
over a serial port. Fortran does not need a BLE stack here; it only needs serial
communication. This project uses `ISO_C_BINDING` to call `libserialport`.

## Requirements

Install the required packages with Homebrew:

```sh
brew install gcc libserialport pkg-config
```

You also need a BleuIO USB dongle connected to the Mac.

## Build

```sh
make
```

This creates:

```sh
./bleuio_fortran_scanner
```

## Run

```sh
./bleuio_fortran_scanner
```

The program automatically searches for a BleuIO dongle using:

- VID: `0x2dcf`
- PID: `0x6002`

It then starts scanning for HibouAir advertisements with:

```text
AT+FINDSCANDATA=FF5B07
```

## Expected Output

```text
BleuIO Fortran HibouAir Scanner
--------------------------------
Searching for BleuIO dongle...
Connected: /dev/tty.usbmodemXXXX

  Sensor ID: 123ABC
      Light: 52 Lux
   Pressure: 1012.4 hPA
Temperature: 23.6 C
   Humidity: 45.1 %rh
        CO2: 612 ppm
```

For a PM sensor board:

```text
  Sensor ID: 456DEF
      Light: 38 Lux
   Pressure: 1011.8 hPA
Temperature: 22.9 C
   Humidity: 47.2 %rh
     PM 1.0: 2.1 ug/m3
     PM 2.5: 4.8 ug/m3
      PM 10: 7.3 ug/m3
        CO2: 0 ppm
```

Stop the program with `Ctrl-C`.

## Files

- `src/libserialport_bindings.f90` contains the small `ISO_C_BINDING` interface
  for the libserialport calls used here.
- `src/serial_utils.f90` finds, opens, configures, reads from, writes to, and
  closes the serial port.
- `src/bleuio_commands.f90` contains simple BleuIO AT command helpers.
- `src/simple_json.f90` extracts only the predictable fields needed from BleuIO
  scan output.
- `src/hibouair_decoder.f90` decodes HibouAir manufacturer data and prints the
  sensor values.
- `src/main.f90` contains the main scanner flow.
