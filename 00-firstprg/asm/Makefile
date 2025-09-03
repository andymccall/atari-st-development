# ----------------------------
# Makefile Options
# ----------------------------

NAME			   	= FIRSTPRG
RM                 	= rm -f
VASM			   	= vasmm68k_mot
VASM_FLAGS        	= -Ftos
HATARI_EMU     		= hatari
HATARI_EMU_FLAGS 	= --machine st --tos /home/andymccall/development/tools/hatari/build/files/tos-1.04-uk.rom
RELEASE_DIR 	   	= release
# ----------------------------

default: all

all:
	@echo "Building project..."
	mkdir -p bin
	$(VASM) $(VASM_FLAGS) -o bin/$(NAME).PRG src/main.asm

clean:
	@echo "Cleaning project..."
	rm -rf bin
	rm -rf release
	rm -rf src/*.bin
	rm -rf $(NAME)*.zip

run:
	@echo "Launching emulator..."
	$(HATARI_EMU) $(HATARI_EMU_FLAGS) --harddrive bin/