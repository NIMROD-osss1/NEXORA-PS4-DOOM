// PS4 Homebrew starter (OpenOrbis). Shows a notification on screen, then exits after 10 seconds.
#include <stdio.h>
#include <string.h>
#include <unistd.h>

extern "C" {
// Weak: if the stub library does not export it, linking still succeeds and the pointer is null.
int sceKernelSendNotificationRequest(int device, void *request, size_t size, int blocking) __attribute__((weak));
}

struct NotifyRequest {
    char useless1[45];
    char message[3075];
};

static void notify(const char *text) {
    if (!sceKernelSendNotificationRequest) return;
    NotifyRequest req;
    memset(&req, 0, sizeof(req));
    strncpy(req.message, text, sizeof(req.message) - 1);
    sceKernelSendNotificationRequest(0, &req, sizeof(req), 0);
}

int main() {
    printf("Hello from my PS4 homebrew!\n");
    notify("Hello from my PS4 homebrew!");
    sleep(10);
    return 0;
}
