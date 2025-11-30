TARGET = input.gb

$(TARGET): main.asm
	rgbasm -o input.o main.asm
	rgblink -o $(TARGET) input.o
	rgbfix -v -p 0 $(TARGET)

run:
	java -jar ~/Emulicious/Emulicious.jar $(TARGET)

clean:
	rm -f $(TARGET)

br:
	rgbasm -o input.o main.asm
	rgblink -o $(TARGET) input.o
	rgbfix -v -p 0 $(TARGET)
	java -jar ~/Emulicious/Emulicious.jar $(TARGET)
