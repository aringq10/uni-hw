/* 
 * trans.c - Matrix transpose B = A^T
 *
 * Each transpose function must have a prototype of the form:
 * void trans(int M, int N, int A[N][M], int B[M][N]);
 *
 * A transpose function is evaluated by counting the number of misses
 * on a 1KB direct mapped cache with a block size of 32 bytes.
 */ 
#include <stdio.h>
#include "cachelab.h"

int is_transpose(int M, int N, int A[N][M], int B[M][N]);

void tranpose_submit(int M, int N, int A[N][M], int B[M][N]);
void transpose_1(int M, int N, int A[N][M], int B[M][N]);
void transpose_2(int M, int N, int A[N][M], int B[M][N]);
void transpose_3(int M, int N, int A[N][M], int B[M][N]);
void trans(int M, int N, int A[N][M], int B[M][N]);

/* 
 * transpose_submit - This is the solution transpose function that you
 *     will be graded on for Part B of the assignment. Do not change
 *     the description string "Transpose submission", as the driver
 *     searches for that string to identify the transpose function to
 *     be graded. 
 */
char transpose_submit_desc[] = "Transpose submission";
void transpose_submit(int M, int N, int A[N][M], int B[M][N])
{
    if (M == 32 && N == 32) {
        return transpose_1(M, N, A, B); // 288 misses
    } else if (M == 64 && N == 64) {
        return transpose_2(M, N, A, B); // 1428 misses
    } else if (M == 61 && N == 67) {
        return transpose_3(M, N, A, B); // 1994 misses
    }
}

char transpose_1_desc[] = "blocking, 8x8 with 8 local vars";
void transpose_1(int M, int N, int A[N][M], int B[M][N])
{
    int i, j, ii;

    for (i = 0; i < N; i += 8) {
        for (j = 0; j < M; j += 8) {
            for (ii = i; ii < i + 8; ii++) {
                int i1 = A[ii][j];
                int i2 = A[ii][j + 1];
                int i3 = A[ii][j + 2];
                int i4 = A[ii][j + 3];
                int i5 = A[ii][j + 4];
                int i6 = A[ii][j + 5];
                int i7 = A[ii][j + 6];
                int i8 = A[ii][j + 7];

                B[j][ii] = i1;
                B[j + 1][ii] = i2;
                B[j + 2][ii] = i3;
                B[j + 3][ii] = i4;
                B[j + 4][ii] = i5;
                B[j + 5][ii] = i6;
                B[j + 6][ii] = i7;
                B[j + 7][ii] = i8;
            }
        }
    }
}

char transpose_2_desc[] = "blocking, 4x4 with 4 local vars";
void transpose_2(int M, int N, int A[N][M], int B[M][N])
{
    int i, j, ii;
    int i1, i2, i3, i4;
    bool up = true;

    for (i = 0; i < N; i += 8) {
        for (j = 0; j < M; j += 4) {
            if (up) {
                for (ii = i; ii < i + 8; ii++) {
                    i1 = A[ii][j];
                    i2 = A[ii][j + 1];
                    i3 = A[ii][j + 2];
                    i4 = A[ii][j + 3];

                    B[j][ii] = i1;
                    B[j + 1][ii] = i2;
                    B[j + 2][ii] = i3;
                    B[j + 3][ii] = i4;
                }

                up = false;
            } else {
                for (ii = i + 7; ii >= i; ii--) {
                    i1 = A[ii][j];
                    i2 = A[ii][j + 1];
                    i3 = A[ii][j + 2];
                    i4 = A[ii][j + 3];

                    B[j][ii] = i1;
                    B[j + 1][ii] = i2;
                    B[j + 2][ii] = i3;
                    B[j + 3][ii] = i4;
                }

                up = true;
            }
        }
    }
}

char transpose_3_desc[] = "blocking, 8x8 with 8 local vars for 61x67";
void transpose_3(int M, int N, int A[N][M], int B[M][N])
{
    int i, j, ii;
    int i1, i2, i3, i4, i5, i6, i7, i8;

    for (i = 0; i < 64; i += 8) {
        for (j = 0; j < 56; j += 8) {
            for (ii = i; ii < i + 8; ii++) {
                i1 = A[ii][j];
                i2 = A[ii][j + 1];
                i3 = A[ii][j + 2];
                i4 = A[ii][j + 3];
                i5 = A[ii][j + 4];
                i6 = A[ii][j + 5];
                i7 = A[ii][j + 6];
                i8 = A[ii][j + 7];

                B[j][ii] = i1;
                B[j + 1][ii] = i2;
                B[j + 2][ii] = i3;
                B[j + 3][ii] = i4;
                B[j + 4][ii] = i5;
                B[j + 5][ii] = i6;
                B[j + 6][ii] = i7;
                B[j + 7][ii] = i8;
            }
        }
    }

    for (j = 0; j < 56; j += 8) {
        for (ii = 64; ii < i + 3; ii++) {
            i1 = A[ii][j];
            i2 = A[ii][j + 1];
            i3 = A[ii][j + 2];
            i4 = A[ii][j + 3];
            i5 = A[ii][j + 4];
            i6 = A[ii][j + 5];
            i7 = A[ii][j + 6];
            i8 = A[ii][j + 7];

            B[j][ii] = i1;
            B[j + 1][ii] = i2;
            B[j + 2][ii] = i3;
            B[j + 3][ii] = i4;
            B[j + 4][ii] = i5;
            B[j + 5][ii] = i6;
            B[j + 6][ii] = i7;
            B[j + 7][ii] = i8;
        }
    }

    j = 56;

    for (i = 0; i < 64; i += 8) {
        for (ii = i; ii < i + 8; ii++) {
            i1 = A[ii][j];
            i2 = A[ii][j + 1];
            i3 = A[ii][j + 2];
            i4 = A[ii][j + 3];
            i5 = A[ii][j + 4];

            B[j][ii] = i1;
            B[j + 1][ii] = i2;
            B[j + 2][ii] = i3;
            B[j + 3][ii] = i4;
            B[j + 4][ii] = i5;
        }
    }

    j = 56;

    for (ii = 64; ii < i + 3; ii++) {
        i1 = A[ii][j];
        i2 = A[ii][j + 1];
        i3 = A[ii][j + 2];
        i4 = A[ii][j + 3];
        i5 = A[ii][j + 4];

        B[j][ii] = i1;
        B[j + 1][ii] = i2;
        B[j + 2][ii] = i3;
        B[j + 3][ii] = i4;
        B[j + 4][ii] = i5;
    }
}

/* 
 * You can define additional transpose functions below. We've defined
 * a simple one below to help you get started. 
 */ 

/* 
 * trans - A simple baseline transpose function, not optimized for the cache.
 */
char trans_desc[] = "Simple row-wise scan transpose";
void trans(int M, int N, int A[N][M], int B[M][N])
{
    int i, j, tmp;

    for (i = 0; i < N; i++) {
        for (j = 0; j < M; j++) {
            tmp = A[i][j];
            B[j][i] = tmp;
        }
    }
}

/*
 * registerFunctions - This function registers your transpose
 *     functions with the driver.  At runtime, the driver will
 *     evaluate each of the registered functions and summarize their
 *     performance. This is a handy way to experiment with different
 *     transpose strategies.
 */
void registerFunctions()
{
    /* Register your solution function */
    registerTransFunction(transpose_submit, transpose_submit_desc); 
}

/* 
 * is_transpose - This helper function checks if B is the transpose of
 *     A. You can check the correctness of your transpose by calling
 *     it before returning from the transpose function.
 */
int is_transpose(int M, int N, int A[N][M], int B[M][N])
{
    int i, j;

    for (i = 0; i < N; i++) {
        for (j = 0; j < M; ++j) {
            if (A[i][j] != B[j][i]) {
                return 0;
            }
        }
    }
    return 1;
}

