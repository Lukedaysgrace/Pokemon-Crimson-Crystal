// Print the rgbgfx options that keep an indexed PNG's own color order.
//
// Without them, rgbgfx numbers only the colors a picture really uses, so a
// four-color palette with one unused entry would come out with its colors
// shifted. RGB(A) and grayscale PNGs need no options.

#include <stdio.h>
#include <string.h>

static unsigned long read32(const unsigned char *b) {
	return (unsigned long)b[0] << 24 | (unsigned long)b[1] << 16 | (unsigned long)b[2] << 8 | b[3];
}

int main(int argc, char *argv[]) {
	unsigned char buf[33];
	if (argc != 2) {
		fprintf(stderr, "Usage: png_colors file.png\n");
		return 1;
	}
	FILE *f = fopen(argv[1], "rb");
	if (!f) {
		perror(argv[1]);
		return 1;
	}
	// signature (8), then the IHDR chunk (25), whose color type is byte 25
	if (fread(buf, 1, 33, f) != 33 || memcmp(buf, "\x89PNG", 4)) {
		fprintf(stderr, "%s: not a PNG file\n", argv[1]);
		return 1;
	}
	if (buf[25] == 3) {
		while (fread(buf, 1, 8, f) == 8 && memcmp(buf + 4, "IDAT", 4)) {
			unsigned long length = read32(buf);
			if (!memcmp(buf + 4, "PLTE", 4)) {
				if (length <= 4 * 3) {
					puts("-c embedded");
				}
				break;
			}
			if (fseek(f, (long)length + 4, SEEK_CUR)) {
				break;
			}
		}
	}
	fclose(f);
	return 0;
}
