#include "cachelab.h"
#include <stddef.h>
#include <stdio.h>
#include <unistd.h>
#include <stdlib.h>
#include <getopt.h>
#include <errno.h>
#include <stdint.h>
#include <ctype.h>

extern char *optarg;

typedef struct options {
    bool verbose;
    size_t s;
    size_t E;
    size_t b;
    char *file;
} options;

void usage(char program[]) {
    printf("Usage: %s [-hv] -s <num> -E <num> -b <num> -t <file>\n"
           "Options:\n"
           "  -h         Print this help message.\n"
           "  -v         Optional verbose flag.\n"
           "  -s <num>   Number of set index bits.\n"
           "  -E <num>   Number of lines per set.\n"
           "  -b <num>   Number of block offset bits.\n"
           "  -t <file>  Trace file.\n", program);
}

void error(char program[], char message[]) {
    fprintf(stderr, "%s: %s\n\n", program, message);
    usage(program);
    exit(EXIT_FAILURE);
}

bool parse_size(const char *s, size_t *out)
{
    if (!s || !*s)
        return false;

    if (isspace((unsigned char)*s) || *s == '-')
        return false;

    char *end;
    errno = 0;
    unsigned long long v = strtoull(s, &end, 10);

    if (errno == ERANGE)
        return false;
    if (end == s || *end != '\0')
        return false;
    if (v > SIZE_MAX)
        return false;

    *out = (size_t)v;
    return true;
}

options parse_options(int argc, char *argv[]) {
    int opt;
    bool verbose = false;
    bool s_set = false, E_set = false, b_set = false;
    size_t s, E, b;
    char *file = nullptr;

    while ((opt = getopt(argc, argv, "hvs:E:b:t:")) != -1) {
        switch (opt) {
            case 'h':
                usage(argv[0]);
                exit(EXIT_SUCCESS);
            case 'v':
                verbose = true;
                break;
            case 's':
                s_set = true;
                if (!parse_size(optarg, &s))
                    error(argv[0], "invalid s value");
                break;
            case 'E':
                E_set = true;
                if (!parse_size(optarg, &E))
                    error(argv[0], "invalid E value");
                break;
            case 'b':
                b_set = true;
                if (!parse_size(optarg, &b))
                    error(argv[0], "invalid b value");
                break;
            case 't':
                file = optarg;
                break;
            default:
                printf("\n");
                usage(argv[0]);
                exit(EXIT_FAILURE);
        }
    }

    if (!s_set || !E_set || !b_set || !file)
        error(argv[0], "missing arguments");

    return (options){
        .verbose = verbose,
        .s = s,
        .E = E,
        .b = b,
        .file = file
    };
}

typedef struct cache_stats {
    size_t hits;
    size_t misses;
    size_t evictions;
} cache_stats;

typedef struct cache_line {
    bool valid;
    unsigned long long tag;
    size_t lru_i; // least-recently used index, higher = older
} cache_line;

typedef struct cache {
    cache_line *sets;
    size_t s;
    size_t E;
    size_t b;
} cache;

void perform_cache_op(cache *cache, cache_stats *stats, size_t addr) {
    size_t s_i = (addr >> cache->b) & ((1 << cache->s) - 1);
    size_t tag = addr >> (cache->b + cache->s);
    size_t E = cache->E;

    cache_line *set = &cache->sets[s_i * E];
    cache_line *line = nullptr;

    for (size_t i = 0; i < E; i++) {
        if (set[i].valid && set[i].tag == tag) {
            line = &set[i];
            break;
        }
    }

    if (line) {
        for (size_t i = 0; i < E; i++) {
            if (set[i].valid && set[i].lru_i < line->lru_i) {
                set[i].lru_i++;
            }
        }
        line->lru_i = 1;
        stats->hits++;
        return;
    }

    stats->misses++;
    cache_line *target = nullptr;

    for (size_t i = 0; i < E; i++) {
        if (!set[i].valid) {
            target = &set[i];
            break;
        }
    }

    if (target) {
        for (size_t i = 0; i < E; i++) {
            if (set[i].valid) {
                set[i].lru_i++;
            }
        }
        target->valid = true;
        target->tag = tag;
        target->lru_i = 1;
        return;
    }

    stats->evictions++;

    for (size_t i = 0; i < E; i++) {
        if (!target) {
            target = &set[i];
        } else if (target->lru_i < set[i].lru_i) {
            target = &set[i];
        }
    }

    for (size_t i = 0; i < E; i++) {
        if (set[i].lru_i < target->lru_i) {
            set[i].lru_i++;
        }
    }
    target->tag = tag;
    target->lru_i = 1;

    return;
}

int main(int argc, char *argv[])
{
    options opts = parse_options(argc, argv);

    cache_stats stats = {};
    cache_line lines[1 << opts.s][opts.E] = {};

    cache c = {
        .sets = (cache_line *)lines,
        .s = opts.s,
        .E = opts.E,
        .b = opts.b,
    };

    // little test with s=2, E=1, b=2
    perform_cache_op(&c, &stats, 0x0000000012345678); // miss
    perform_cache_op(&c, &stats, 0x0000000012345678); // hit
    perform_cache_op(&c, &stats, 0x0000000012345688); // eviction

    printf(
        "verbose=%d;\n"
        "s=%zu; E=%zu; b=%zu\n"
        "file=%s\n"
        "line count=%zu\n",
        opts.verbose,
        opts.s, opts.E, opts.b,
        opts.file,
        (1 << opts.s) * opts.E
    );

    printSummary(stats.hits, stats.misses, stats.evictions);

    return 0;
}
