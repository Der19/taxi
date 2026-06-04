# ================================================================
# Makefile  –  Compilation du projet polynômes en C
# ================================================================
#
# Utilisation :
#   make          →  compiler
#   make run      →  compiler et exécuter
#   make clean    →  supprimer les fichiers générés
# ================================================================

CC      = gcc
CFLAGS  = -Wall -Wextra -g -std=c99
LDFLAGS = -lm

TARGET  = polynome
SRCS    = main.c polynome.c
OBJS    = $(SRCS:.c=.o)

# Règle par défaut
all: $(TARGET)

# Édition de liens
$(TARGET): $(OBJS)
	$(CC) $(CFLAGS) -o $@ $^ $(LDFLAGS)

# Compilation de chaque .c (dépend aussi du header)
%.o: %.c polynome.h
	$(CC) $(CFLAGS) -c $< -o $@

# Compiler et exécuter directement
run: $(TARGET)
	./$(TARGET)

# Nettoyage
clean:
	rm -f $(OBJS) $(TARGET)

.PHONY: all run clean
