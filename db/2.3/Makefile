# 2.3. C23 + įterptasis SQL (PostgreSQL ECPG, statinis SQL)
# Kompiliuota tikrinant su gcc 14.2 (-std=c23) ir ECPG 17.x / PostgreSQL 17.2.

CC       ?= gcc
ECPG     ?= ecpg
PGCONFIG ?= pg_config

CFLAGS   ?= -std=c23 -O2 -Wall -Wextra
PG_INCDIR = $(shell $(PGCONFIG) --includedir)
PG_LIBDIR = $(shell $(PGCONFIG) --libdir)

CPPFLAGS += -I$(PG_INCDIR)
LDLIBS   += -L$(PG_LIBDIR) -Wl,-rpath-link,$(PG_LIBDIR) -lecpg

all: skrydziai

skrydziai.c: skrydziai.pgc
	$(ECPG) -I$(PG_INCDIR) -o $@ $<

skrydziai: skrydziai.c
	$(CC) $(CPPFLAGS) $(CFLAGS) -o $@ $< $(LDLIBS)

clean:
	rm -f skrydziai skrydziai.c

.PHONY: all clean
