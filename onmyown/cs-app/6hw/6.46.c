#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#define N 15000

void usage(char *program) {
    printf("%s [t]\n", program);
    printf("  t - run test on algo's result\n");
}

// 2028123693
// 9 CPE
void col_convert(int *G, int dim) {
    int i, j;
    for (i = 0; i < dim; i++) {
        for (j = i + 1; j < dim; j++) {
            int v = G[j*dim + i] || G[i*dim + j];
            G[j*dim + i] = G[i*dim + j] = v;
        }
    }
}

// 756040494
// 3.36 CPE
void col_convert_2(int *G, int dim) {
    int i, j;
    for (i = 0; i < dim - 2; i += 2) {
        j = i + 1;
        int *d1 = G + (i * dim + j);
        int *d2 = d1 + 1;
        int *d3 = d2 + dim;
        int *d4 = G + (j * dim + i);
        int *d5 = d4 + dim;
        int *d6 = d5 + 1;
        *d1 = *d4 = *d1 || *d4;
        *d2 = *d5 = *d2 || *d5;
        *d3 = *d6 = *d3 || *d6;
        for (j += 2; j < dim; j++) {
            int v1 = G[j*dim + i] || G[i*dim + j];
            int v2 = G[j*dim + i + 1] || G[i*dim + j + dim];
            G[j*dim + i] = G[i*dim + j] = v1;
            G[j*dim + i + 1] = G[i*dim + j + dim] = v2;
        }
    }

    for (; i < dim; i++) {
        for (j = i + 1; j < dim; j++) {
            int v = G[j*dim + i] || G[i*dim + j];
            G[j*dim + i] = G[i*dim + j] = v;
        }
    }
}

// 756040494
// 3.36 CPE
void col_convert_3(int *G, int dim) {
    int i, j;

    int dim2 = 2 * dim;
    for (i = 0; i < dim - 3; i += 3) {
        j = i + 1;
        int idim = i * dim;
        int jdim = j * dim;
        G[jdim + i]            = G[idim + j]            = G[jdim + i]            || G[idim + j];
        G[jdim + i + dim]      = G[idim + j + 1]        = G[jdim + i + dim]      || G[idim + j + 1];
        G[jdim + i + dim2]     = G[idim + j + 2]        = G[jdim + i + dim2]     || G[idim + j + 2];
        G[jdim + i + dim + 1]  = G[idim + j + dim + 1]  = G[jdim + i + dim + 1]  || G[idim + j + dim + 1];
        G[jdim + i + dim2 + 1] = G[idim + j + dim + 2]  = G[jdim + i + dim2 + 1] || G[idim + j + dim + 2];
        G[jdim + i + dim2 + 2] = G[idim + j + dim2 + 2] = G[jdim + i + dim2 + 2] || G[idim + j + dim2 + 2];
        for (j += 3; j < dim; j++) {
            jdim = j * dim;
            G[jdim + i]     = G[idim + j]        = G[jdim + i]     || G[idim + j];
            G[jdim + i + 1] = G[idim + j + dim]  = G[jdim + i + 1] || G[idim + j + dim];
            G[jdim + i + 2] = G[idim + j + dim2] = G[jdim + i + 2] || G[idim + j + dim2];
        }
    }

    for (; i < dim; i++) {
        for (j = i + 1; j < dim; j++) {
            int v = G[j*dim + i] || G[i*dim + j];
            G[j*dim + i] = G[i*dim + j] = v;
        }
    }
}
// n/2 * (2 reads + 2 writes + OR) = n reads and n writes and n/2 ORs
// 9n cycles per n^2 elements = 9/n CPE
// 695141311
// 3.09 CPE
void col_convert_4(int *G, int dim) {
    int i, j;

    int dim2 = 2 * dim;
    int dim3 = dim2 + dim;
    for (i = 0; i < dim - 4; i += 4) {
        j = i + 1;
        int idim = i * dim;
        int jdim = j * dim;

        G[jdim + i]            = G[idim + j]            = G[jdim + i]            || G[idim + j];

        G[jdim + i + dim]      = G[idim + j + 1]        = G[jdim + i + dim]      || G[idim + j + 1];
        G[jdim + i + dim + 1]  = G[idim + j + dim + 1]  = G[jdim + i + dim + 1]  || G[idim + j + dim + 1];

        G[jdim + i + dim2]     = G[idim + j + 2]        = G[jdim + i + dim2]     || G[idim + j + 2];
        G[jdim + i + dim2 + 1] = G[idim + j + dim + 2]  = G[jdim + i + dim2 + 1] || G[idim + j + dim + 2];
        G[jdim + i + dim2 + 2] = G[idim + j + dim2 + 2] = G[jdim + i + dim2 + 2] || G[idim + j + dim2 + 2];

        G[jdim + i + dim3]     = G[idim + j + 3]        = G[jdim + i + dim3]     || G[idim + j + 3];
        G[jdim + i + dim3 + 1] = G[idim + j + 3 + dim]  = G[jdim + i + dim3 + 1] || G[idim + j + 3 + dim];
        G[jdim + i + dim3 + 2] = G[idim + j + 3 + dim2] = G[jdim + i + dim3 + 2] || G[idim + j + 3 + dim2];
        G[jdim + i + dim3 + 3] = G[idim + j + 3 + dim3] = G[jdim + i + dim3 + 3] || G[idim + j + 3 + dim3];

        for (j += 4; j < dim; j++) {
            jdim = j * dim;
            G[jdim + i]     = G[idim + j]        = G[jdim + i]     || G[idim + j];
            G[jdim + i + 1] = G[idim + j + dim]  = G[jdim + i + 1] || G[idim + j + dim];
            G[jdim + i + 2] = G[idim + j + dim2] = G[jdim + i + 2] || G[idim + j + dim2];
            G[jdim + i + 3] = G[idim + j + dim3] = G[jdim + i + 3] || G[idim + j + dim3];
        }
    }

    for (; i < dim; i++) {
        for (j = i + 1; j < dim; j++) {
            int v = G[j*dim + i] || G[i*dim + j];
            G[j*dim + i] = G[i*dim + j] = v;
        }
    }
}

// 764837879
// 3.4 CPE
void col_convert_8(int *G, int dim) {
    int i, j;

    int dim1 = dim;
    int dim2 = 2 * dim1;
    int dim3 = dim2 + dim1;
    int dim4 = dim3 + dim1;
    int dim5 = dim4 + dim1;
    int dim6 = dim5 + dim1;
    int dim7 = dim6 + dim1;
    for (i = 0; i < dim1 - 8; i += 8) {
        j = i + 1;
        int idim = i * dim1;
        int jdim = j * dim1;

        G[jdim + i]            = G[idim + j]            = G[jdim + i]            || G[idim + j];

        G[jdim + i + dim1]     = G[idim + j + 1]        = G[jdim + i + dim1]     || G[idim + j + 1];
        G[jdim + i + dim1 + 1] = G[idim + j + 1 + dim1] = G[jdim + i + dim1 + 1] || G[idim + j + 1 + dim1];

        G[jdim + i + dim2]     = G[idim + j + 2]        = G[jdim + i + dim2]     || G[idim + j + 2];
        G[jdim + i + dim2 + 1] = G[idim + j + 2 + dim1] = G[jdim + i + dim2 + 1] || G[idim + j + dim1 + 2];
        G[jdim + i + dim2 + 2] = G[idim + j + 2 + dim2] = G[jdim + i + dim2 + 2] || G[idim + j + dim2 + 2];

        G[jdim + i + dim3]     = G[idim + j + 3]        = G[jdim + i + dim3]     || G[idim + j + 3];
        G[jdim + i + dim3 + 1] = G[idim + j + 3 + dim1] = G[jdim + i + dim3 + 1] || G[idim + j + 3 + dim1];
        G[jdim + i + dim3 + 2] = G[idim + j + 3 + dim2] = G[jdim + i + dim3 + 2] || G[idim + j + 3 + dim2];
        G[jdim + i + dim3 + 3] = G[idim + j + 3 + dim3] = G[jdim + i + dim3 + 3] || G[idim + j + 3 + dim3];

        G[jdim + i + dim4]     = G[idim + j + 4]        = G[jdim + i + dim4]     || G[idim + j + 4];
        G[jdim + i + dim4 + 1] = G[idim + j + 4 + dim1] = G[jdim + i + dim4 + 1] || G[idim + j + 4 + dim1];
        G[jdim + i + dim4 + 2] = G[idim + j + 4 + dim2] = G[jdim + i + dim4 + 2] || G[idim + j + 4 + dim2];
        G[jdim + i + dim4 + 3] = G[idim + j + 4 + dim3] = G[jdim + i + dim4 + 3] || G[idim + j + 4 + dim3];
        G[jdim + i + dim4 + 4] = G[idim + j + 4 + dim4] = G[jdim + i + dim4 + 4] || G[idim + j + 4 + dim4];

        G[jdim + i + dim5]     = G[idim + j + 5]        = G[jdim + i + dim5]     || G[idim + j + 5];
        G[jdim + i + dim5 + 1] = G[idim + j + 5 + dim1] = G[jdim + i + dim5 + 1] || G[idim + j + 5 + dim1];
        G[jdim + i + dim5 + 2] = G[idim + j + 5 + dim2] = G[jdim + i + dim5 + 2] || G[idim + j + 5 + dim2];
        G[jdim + i + dim5 + 3] = G[idim + j + 5 + dim3] = G[jdim + i + dim5 + 3] || G[idim + j + 5 + dim3];
        G[jdim + i + dim5 + 4] = G[idim + j + 5 + dim4] = G[jdim + i + dim5 + 4] || G[idim + j + 5 + dim4];
        G[jdim + i + dim5 + 5] = G[idim + j + 5 + dim5] = G[jdim + i + dim5 + 5] || G[idim + j + 5 + dim5];

        G[jdim + i + dim6]     = G[idim + j + 6]        = G[jdim + i + dim6]     || G[idim + j + 6];
        G[jdim + i + dim6 + 1] = G[idim + j + 6 + dim1] = G[jdim + i + dim6 + 1] || G[idim + j + 6 + dim1];
        G[jdim + i + dim6 + 2] = G[idim + j + 6 + dim2] = G[jdim + i + dim6 + 2] || G[idim + j + 6 + dim2];
        G[jdim + i + dim6 + 3] = G[idim + j + 6 + dim3] = G[jdim + i + dim6 + 3] || G[idim + j + 6 + dim3];
        G[jdim + i + dim6 + 4] = G[idim + j + 6 + dim4] = G[jdim + i + dim6 + 4] || G[idim + j + 6 + dim4];
        G[jdim + i + dim6 + 5] = G[idim + j + 6 + dim5] = G[jdim + i + dim6 + 5] || G[idim + j + 6 + dim5];
        G[jdim + i + dim6 + 6] = G[idim + j + 6 + dim6] = G[jdim + i + dim6 + 6] || G[idim + j + 6 + dim6];

        G[jdim + i + dim7]     = G[idim + j + 7]        = G[jdim + i + dim7]     || G[idim + j + 7];
        G[jdim + i + dim7 + 1] = G[idim + j + 7 + dim1] = G[jdim + i + dim7 + 1] || G[idim + j + 7 + dim1];
        G[jdim + i + dim7 + 2] = G[idim + j + 7 + dim2] = G[jdim + i + dim7 + 2] || G[idim + j + 7 + dim2];
        G[jdim + i + dim7 + 3] = G[idim + j + 7 + dim3] = G[jdim + i + dim7 + 3] || G[idim + j + 7 + dim3];
        G[jdim + i + dim7 + 4] = G[idim + j + 7 + dim4] = G[jdim + i + dim7 + 4] || G[idim + j + 7 + dim4];
        G[jdim + i + dim7 + 5] = G[idim + j + 7 + dim5] = G[jdim + i + dim7 + 5] || G[idim + j + 7 + dim5];
        G[jdim + i + dim7 + 6] = G[idim + j + 7 + dim6] = G[jdim + i + dim7 + 6] || G[idim + j + 7 + dim6];
        G[jdim + i + dim7 + 7] = G[idim + j + 7 + dim7] = G[jdim + i + dim7 + 7] || G[idim + j + 7 + dim7];

        for (j += 8; j < dim1; j++) {
            jdim = j * dim1;
            G[jdim + i]     = G[idim + j]        = G[jdim + i]     || G[idim + j];
            G[jdim + i + 1] = G[idim + j + dim1] = G[jdim + i + 1] || G[idim + j + dim1];
            G[jdim + i + 2] = G[idim + j + dim2] = G[jdim + i + 2] || G[idim + j + dim2];
            G[jdim + i + 3] = G[idim + j + dim3] = G[jdim + i + 3] || G[idim + j + dim3];
            G[jdim + i + 4] = G[idim + j + dim4] = G[jdim + i + 4] || G[idim + j + dim4];
            G[jdim + i + 5] = G[idim + j + dim5] = G[jdim + i + 5] || G[idim + j + dim5];
            G[jdim + i + 6] = G[idim + j + dim6] = G[jdim + i + 6] || G[idim + j + dim6];
            G[jdim + i + 7] = G[idim + j + dim7] = G[jdim + i + 7] || G[idim + j + dim7];
        }
    }

    for (; i < dim1; i++) {
        for (j = i + 1; j < dim1; j++) {
            int v = G[j*dim1 + i] || G[i*dim1 + j];
            G[j*dim1 + i] = G[i*dim1 + j] = v;
        }
    }
}

int test() {
    int *src = (int *)malloc(sizeof(int) * N * N);
    if (!src) return 2;

    int *dst = (int *)malloc(sizeof(int) * N * N);
    if (!dst) { free(src); return 2; }

    srandom(time(NULL));
    for (int i = 0; i < N * N; i++) {
        src[i] = random() & 1;
    }

    memcpy(dst, src, N * N * sizeof(int));

    col_convert_8(dst, N);

    int dim = N;
    int i, j;
    for (i = 0; i < dim; i++)
        for (j = i + 1; j < dim; j++) {
            int v = src[j*dim + i] || src[i*dim + j];
            if (dst[j*dim + i] != v || dst[i*dim + j] != v) {
                printf("[%d][%d]\n", i, j);
                return 1;
            }
        }

    return 0;
}

int run() {
    int *src = (int *)malloc(sizeof(int) * N * N);
    if (!src) return 2;

    col_convert_8(src, N);

    return 0;
}

int main(int argc, char **argv) {
    int t = 0;
    if (argc == 2) {
        if (strcmp(argv[1], "t") == 0) {
            t = 1;
        } else if (strcmp(argv[1], "--help") == 0) {
            usage(argv[0]);
            return 0;
        } else {
            usage(argv[0]);
            return 1;
        }
    } else if (argc != 1) {
        usage(argv[0]);
        return 1;
    }

    printf("RUNNING %s\n", t ? "TEST" : "NORMAL");
    int r = t ? test() : run();
    if (r == 2) printf("FAILED MALLOC\n");
    else if (r != 0) printf("INCORRECT IMPLEMENTATION\n");

    return r;
}
