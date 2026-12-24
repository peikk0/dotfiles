LOCK_BGS = lock-bg-dark lock-bg-light

all: $(LOCK_BGS)

lock-bg-%: ../sway/wallpaper-%
	magick $< -colorspace Gray -blur 0x8 $@

clean:
	rm -f $(LOCK_BGS)

.PHONY: all clean
