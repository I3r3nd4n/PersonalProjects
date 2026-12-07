#include <windows.h>
#include <commctrl.h>

#define IDC_GROUPBOX 101
#define IDC_CHECKBOX 102
#define IDC_COMBOBOX 103
#define IDC_EDITLOG  104
#define IDC_STATUSBAR 105
#define IDC_SLIDER 106

// Forward declaration resolves the linking/declaration error
LRESULT CALLBACK WndProc(HWND hwnd, UINT uMsg, WPARAM wParam, LPARAM lParam);

int WINAPI WinMain(HINSTANCE hInstance, HINSTANCE hPrevInstance, LPSTR lpCmdLine, int nCmdShow) {
    // Register the window class
    WNDCLASSEX wc = { sizeof(WNDCLASSEX) };
    wc.style = CS_HREDRAW | CS_VREDRAW;
    wc.lpfnWndProc = WndProc;
    wc.hInstance = hInstance;
    wc.hCursor = LoadCursor(NULL, IDC_ARROW);
    wc.hbrBackground = (HBRUSH)(COLOR_BTNFACE + 1);
    wc.lpszClassName = TEXT("DAY7LearningClassicUI");

    if (!RegisterClassEx(&wc)) {
        return 0;
    }

    // Create the main window
    HWND hwnd = CreateWindowEx(
        0, TEXT("DAY7LearningClassicUI"), TEXT("DAY7LearningClassicUILauncher"),
        WS_OVERLAPPEDWINDOW | WS_VISIBLE,
        CW_USEDEFAULT, CW_USEDEFAULT, 500, 360,
        NULL, NULL, hInstance, NULL
    );

    if (!hwnd) {
        return 0;
    }

    // Message loop
    MSG msg = {};
    while (GetMessage(&msg, NULL, 0, 0)) {
        TranslateMessage(&msg);
        DispatchMessage(&msg);
    }

    return (int)msg.wParam;
}

LRESULT CALLBACK WndProc(HWND hwnd, UINT uMsg, WPARAM wParam, LPARAM lParam) {
    switch (uMsg) {
    case WM_CREATE: {
        HINSTANCE hInst = ((LPCREATESTRUCT)lParam)->hInstance;

        // 1. Group Box
        CreateWindowEx(
            0, TEXT("BUTTON"), TEXT("Test Button"),
            WS_CHILD | WS_VISIBLE | BS_GROUPBOX,
            10, 10, 460, 140,
            hwnd, (HMENU)IDC_GROUPBOX, hInst, NULL
        );

        // 2. Check Box
        CreateWindowEx(
            0, TEXT("BUTTON"), TEXT("Run test /w higher"),
            WS_CHILD | WS_VISIBLE | BS_AUTOCHECKBOX,
            25, 35, 200, 25,
            hwnd, (HMENU)IDC_CHECKBOX, hInst, NULL
        );

        // 3. Combo Box (Dropdown)
        HWND hwndCombo = CreateWindowEx(
            0, TEXT("COMBOBOX"), NULL,
            WS_CHILD | WS_VISIBLE | CBS_DROPDOWNLIST | CBS_HASSTRINGS,
            25, 75, 250, 150,
            hwnd, (HMENU)IDC_COMBOBOX, hInst, NULL
        );
        SendMessage(hwndCombo, CB_ADDSTRING, 0, (LPARAM)TEXT("Option 1"));
        SendMessage(hwndCombo, CB_ADDSTRING, 0, (LPARAM)TEXT("Option 2"));
        SendMessage(hwndCombo, CB_SETCURSEL, 0, 0);

        // 4. Edit Control (Log / Output Box)
        CreateWindowEx(
            WS_EX_CLIENTEDGE, TEXT("EDIT"), TEXT(""),
            WS_CHILD | WS_VISIBLE | WS_VSCROLL | ES_MULTILINE | ES_AUTOVSCROLL | ES_READONLY,
            10, 160, 460, 120,
            hwnd, (HMENU)IDC_EDITLOG, hInst, NULL
        );

        // 5. Status Bar
        CreateStatusWindow(
            WS_CHILD | WS_VISIBLE | SBARS_SIZEGRIP,
            TEXT(" Ready"),
            hwnd,
            IDC_STATUSBAR
        );

        break;
    }
    case WM_SIZE: {
        HWND hStatus = GetDlgItem(hwnd, IDC_STATUSBAR);
        if (hStatus) {
            SendMessage(hStatus, WM_SIZE, wParam, lParam);
        }
        break;
    }
    case WM_DESTROY:
        PostQuitMessage(0);
        break;
    default:
        return DefWindowProc(hwnd, uMsg, wParam, lParam);
    }
    return 0;
}
