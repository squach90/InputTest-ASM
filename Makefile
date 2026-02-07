TARGET = input.gb

$(TARGET): main.asm
	rgbasm -o input.o main.asm
	rgblink -o $(TARGET) input.o
	rgbfix -v -p 0 $(TARGET)

run: $(TARGET)
	java -jar ~/Tools/Emulicious/Emulicious.jar $(TARGET)

clean:
	rm -f $(TARGET)

