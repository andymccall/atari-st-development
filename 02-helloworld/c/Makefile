# ----------------------------
# Makefile Options
# ----------------------------

NAME			   	= HELLO
RM                 	= rm -f
VBCC_COMPILER	   	= vc
VBCC_FLAGS        	= +tos16
HATARI_EMU     		= hatari
HATARI_EMU_FLAGS 	= --machine st --tos /home/andymccall/development/tools/hatari/build/files/tos-1.04-uk.rom
RELEASE_DIR 	   	= release
# ----------------------------

default: all

all:
	@echo "Building project..."
	mkdir -p bin
	$(VBCC_COMPILER) $(VBCC_FLAGS) src/main.c -o bin/$(NAME).PRG

clean:
	@echo "Cleaning project..."
	rm -rf bin
	rm -rf release
	rm -rf src/*.bin
	rm -rf $(NAME)*.zip

run:
	@echo "Launching emulator..."
	$(HATARI_EMU) $(HATARI_EMU_FLAGS) --harddrive bin/