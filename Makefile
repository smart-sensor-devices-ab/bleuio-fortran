FC := gfortran
PKG_CONFIG := pkg-config
TARGET := bleuio_fortran_scanner
SRC_DIR := src
BUILD_DIR := build

FFLAGS := -Wall -Wextra -std=f2018 $$( $(PKG_CONFIG) --cflags libserialport )
LDLIBS := $$( $(PKG_CONFIG) --libs libserialport )

SOURCES := \
	$(SRC_DIR)/libserialport_bindings.f90 \
	$(SRC_DIR)/serial_utils.f90 \
	$(SRC_DIR)/bleuio_commands.f90 \
	$(SRC_DIR)/simple_json.f90 \
	$(SRC_DIR)/hibouair_decoder.f90 \
	$(SRC_DIR)/main.f90

OBJECTS := $(patsubst $(SRC_DIR)/%.f90,$(BUILD_DIR)/%.o,$(SOURCES))

.PHONY: all clean run

all: $(TARGET)

$(TARGET): $(OBJECTS)
	$(FC) $(OBJECTS) -o $@ $(LDLIBS)

$(BUILD_DIR)/%.o: $(SRC_DIR)/%.f90 | $(BUILD_DIR)
	$(FC) $(FFLAGS) -J$(BUILD_DIR) -c $< -o $@

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

run: $(TARGET)
	./$(TARGET)

clean:
	rm -rf $(BUILD_DIR) $(TARGET)
