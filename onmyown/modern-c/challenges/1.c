#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

void print_array(size_t n, double s[]) {
    for (size_t i = 0; i < n; i++) {
        printf("%.4g ", s[i]);
    }
    printf("\n");
}

double rand_double(void) {
    return rand() / (RAND_MAX + 1.0);
}

double *generate_array(size_t n) {
    double *arr;
    if (!(arr = malloc(n * sizeof(double)))) {
        return nullptr;
    }

    for (size_t i = 0; i < n; i++) {
        arr[i] = rand_double();
    }

    return arr;
}

void merge_arrays(size_t middle, size_t n, double s[], double d[]) {
    size_t i, li = 0, ri = middle;
    for (i = 0; i < n; i++) {
        if (li < middle && (ri >= n || s[li] < s[ri])) {
            d[i] = s[li];
            li++;
        } else {
            d[i] = s[ri];
            ri++;
        }
    }
}

void merge_sort(size_t n, double s[], double d[]) {
    size_t middle = n / 2;

    if (n <= 1) {
        return;
    } else {
        merge_sort(middle, d, s);
        merge_sort(n - middle, d + middle, s + middle);
        merge_arrays(middle, n, d, s);
    }
}

bool is_sorted(size_t n, double s[]) {
    for (size_t i = 1; i < n; i++) {
        if (s[i] < s[i - 1]) {
            return false;
        }
    }

    return true;
}

int main(void) {
    srand(time(nullptr));

    double *s = generate_array(10);
    if (!s) {
        perror("generate array");
        return 1;
    }

    double *d = malloc(10 * sizeof(double));
    if (!d) {
        perror("dest array malloc");
        free(s);
        return 1;
    }

    for (size_t i = 0; i < 10; i++) {
        d[i] = s[i];
    }

    printf("starting array: ");
    print_array(10, s);

    merge_sort(10, s, d);

    printf("sorted array: ");
    print_array(10, s);
    printf("correctly sorted: %s\n", is_sorted(10, s) ? "true" : "false");

    free(s);
    free(d);

    return 0;
}
