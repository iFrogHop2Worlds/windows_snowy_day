const std = @import("std");

// --- Minimal Win32 FFI declarations (avoids std.os.windows version drift) ---
const HWND = ?*anyopaque;
const HDC = ?*anyopaque;
const HINSTANCE = ?*anyopaque;
const HICON = ?*anyopaque;
const HCURSOR = ?*anyopaque;
const HBRUSH = ?*anyopaque;
const HGDIOBJ = ?*anyopaque;
const HBITMAP = ?*anyopaque;
const ATOM = u16;
const BOOL = i32;
const UINT = u32;
const DWORD = u32;
const LONG = i32;
const WPARAM = usize;
const LPARAM = isize;
const LRESULT = isize;

const WNDPROC = *const fn (HWND, UINT, WPARAM, LPARAM) callconv(.winapi) LRESULT;

const POINT = extern struct { x: LONG, y: LONG };
const SIZE = extern struct { cx: LONG, cy: LONG };
const RECT = extern struct { left: LONG, top: LONG, right: LONG, bottom: LONG };

const MSG = extern struct {
    hwnd: HWND,
    message: UINT,
    wParam: WPARAM,
    lParam: LPARAM,
    time: DWORD,
    pt: POINT,
};

const WNDCLASSEXW = extern struct {
    cbSize: UINT = @sizeOf(WNDCLASSEXW),
    style: UINT = 0,
    lpfnWndProc: WNDPROC,
    cbClsExtra: i32 = 0,
    cbWndExtra: i32 = 0,
    hInstance: HINSTANCE,
    hIcon: HICON = null,
    hCursor: HCURSOR = null,
    hbrBackground: HBRUSH = null,
    lpszMenuName: ?[*:0]const u16 = null,
    lpszClassName: [*:0]const u16,
    hIconSm: HICON = null,
};

const BITMAPINFOHEADER = extern struct {
    biSize: DWORD,
    biWidth: LONG,
    biHeight: LONG,
    biPlanes: u16,
    biBitCount: u16,
    biCompression: DWORD,
    biSizeImage: DWORD,
    biXPelsPerMeter: LONG,
    biYPelsPerMeter: LONG,
    biClrUsed: DWORD,
    biClrImportant: DWORD,
};

const BITMAPINFO = extern struct {
    bmiHeader: BITMAPINFOHEADER,
    bmiColors: [1]u32 = .{0},
};

const BLENDFUNCTION = extern struct {
    BlendOp: u8,
    BlendFlags: u8,
    SourceConstantAlpha: u8,
    AlphaFormat: u8,
};

const WS_POPUP: DWORD = 0x80000000;
const WS_EX_LAYERED: DWORD = 0x00080000;
const WS_EX_TOPMOST: DWORD = 0x00000008;
const WS_EX_TOOLWINDOW: DWORD = 0x00000080;
const WS_EX_TRANSPARENT: DWORD = 0x00000020;
const WS_EX_NOACTIVATE: DWORD = 0x08000000;

const SW_SHOW: i32 = 5;
const PM_REMOVE: UINT = 0x0001;
const WM_DESTROY: UINT = 0x0002;
const WM_QUIT: UINT = 0x0012;

const SM_CXSCREEN: i32 = 0;
const SM_CYSCREEN: i32 = 1;

const ULW_ALPHA: DWORD = 0x00000002;
const AC_SRC_OVER: u8 = 0x00;
const AC_SRC_ALPHA: u8 = 0x01;
const BI_RGB: DWORD = 0;
const DIB_RGB_COLORS: UINT = 0;

const VK_ESCAPE: i32 = 0x1B;
const VK_SPACE: i32 = 0x20;
const VK_LEFT: i32 = 0x25;
const VK_RIGHT: i32 = 0x27;
const VK_A: i32 = 0x41;
const VK_D: i32 = 0x44;
const VK_E: i32 = 0x45;

extern "kernel32" fn GetModuleHandleW(lpModuleName: ?[*:0]const u16) callconv(.winapi) HINSTANCE;
extern "kernel32" fn GetTickCount64() callconv(.winapi) u64;
extern "kernel32" fn Sleep(dwMilliseconds: DWORD) callconv(.winapi) void;

extern "user32" fn RegisterClassExW(lpWndClass: *const WNDCLASSEXW) callconv(.winapi) ATOM;
extern "user32" fn CreateWindowExW(
    dwExStyle: DWORD,
    lpClassName: [*:0]const u16,
    lpWindowName: [*:0]const u16,
    dwStyle: DWORD,
    X: i32,
    Y: i32,
    nWidth: i32,
    nHeight: i32,
    hWndParent: HWND,
    hMenu: ?*anyopaque,
    hInstance: HINSTANCE,
    lpParam: ?*anyopaque,
) callconv(.winapi) HWND;
extern "user32" fn ShowWindow(hWnd: HWND, nCmdShow: i32) callconv(.winapi) BOOL;
extern "user32" fn DefWindowProcW(hWnd: HWND, Msg: UINT, wParam: WPARAM, lParam: LPARAM) callconv(.winapi) LRESULT;
extern "user32" fn PostQuitMessage(nExitCode: i32) callconv(.winapi) void;
extern "user32" fn PeekMessageW(lpMsg: *MSG, hWnd: HWND, wMsgFilterMin: UINT, wMsgFilterMax: UINT, wRemoveMsg: UINT) callconv(.winapi) BOOL;
extern "user32" fn TranslateMessage(lpMsg: *const MSG) callconv(.winapi) BOOL;
extern "user32" fn DispatchMessageW(lpMsg: *const MSG) callconv(.winapi) LRESULT;
extern "user32" fn GetSystemMetrics(nIndex: i32) callconv(.winapi) i32;
extern "user32" fn GetAsyncKeyState(vKey: i32) callconv(.winapi) i16;
extern "user32" fn UpdateLayeredWindow(
    hWnd: HWND,
    hdcDst: HDC,
    pptDst: ?*const POINT,
    psize: ?*const SIZE,
    hdcSrc: HDC,
    pptSrc: ?*const POINT,
    crKey: DWORD,
    pblend: ?*const BLENDFUNCTION,
    dwFlags: DWORD,
) callconv(.winapi) BOOL;
extern "user32" fn SetProcessDPIAware() callconv(.winapi) BOOL;

extern "gdi32" fn CreateCompatibleDC(hdc: HDC) callconv(.winapi) HDC;
extern "gdi32" fn CreateDIBSection(
    hdc: HDC,
    pbmi: *const BITMAPINFO,
    usage: UINT,
    ppvBits: *?*u32,
    hSection: ?*anyopaque,
    offset: DWORD,
) callconv(.winapi) HBITMAP;
extern "gdi32" fn SelectObject(hdc: HDC, h: HGDIOBJ) callconv(.winapi) HGDIOBJ;
extern "gdi32" fn DeleteObject(ho: HGDIOBJ) callconv(.winapi) BOOL;
extern "gdi32" fn DeleteDC(hdc: HDC) callconv(.winapi) BOOL;

fn wndProc(hwnd: HWND, msg: UINT, wparam: WPARAM, lparam: LPARAM) callconv(.winapi) LRESULT {
    switch (msg) {
        WM_DESTROY => {
            PostQuitMessage(0);
            return 0;
        },
        else => return DefWindowProcW(hwnd, msg, wparam, lparam),
    }
}

const Flake = struct {
    x: f32,
    y: f32,
    r: f32,
    vy: f32,
    sway_phase: f32,
    sway_speed: f32,
    alpha: u8,
};

const Snowball = struct {
    x: f32,
    radius: f32,
    vx: f32,
    angle: f32,
    active: bool,
};

const Canvas = struct {
    pixels: []u32,
    w: i32,
    h: i32,

    fn clear(self: *Canvas) void {
        @memset(self.pixels, 0);
    }

    fn blendPixel(self: *Canvas, x: i32, y: i32, r: u8, g: u8, b: u8, a: u8) void {
        if (x < 0 or y < 0 or x >= self.w or y >= self.h) return;
        if (a == 0) return;

        const idx: usize = @intCast(y * self.w + x);
        const dst = self.pixels[idx];

        const src_a: u32 = a;
        const inv_a: u32 = 255 - src_a;

        // Premultiplied ARGB (0xAARRGGBB in little-endian memory layout)
        const src_r = (@as(u32, r) * src_a) / 255;
        const src_g = (@as(u32, g) * src_a) / 255;
        const src_b = (@as(u32, b) * src_a) / 255;

        const dst_a = (dst >> 24) & 0xFF;
        const dst_r = (dst >> 16) & 0xFF;
        const dst_g = (dst >> 8) & 0xFF;
        const dst_b = dst & 0xFF;

        const out_a = src_a + (dst_a * inv_a) / 255;
        const out_r = src_r + (dst_r * inv_a) / 255;
        const out_g = src_g + (dst_g * inv_a) / 255;
        const out_b = src_b + (dst_b * inv_a) / 255;

        self.pixels[idx] = (out_a << 24) | (out_r << 16) | (out_g << 8) | out_b;
    }

    fn fillCircle(self: *Canvas, cx: f32, cy: f32, radius: f32, r: u8, g: u8, b: u8, alpha: u8) void {
        const min_x = @max(0, @as(i32, @intFromFloat(@floor(cx - radius - 1))));
        const max_x = @min(self.w - 1, @as(i32, @intFromFloat(@ceil(cx + radius + 1))));
        const min_y = @max(0, @as(i32, @intFromFloat(@floor(cy - radius - 1))));
        const max_y = @min(self.h - 1, @as(i32, @intFromFloat(@ceil(cy + radius + 1))));

        const r2 = radius * radius;
        var y = min_y;
        while (y <= max_y) : (y += 1) {
            const dy = @as(f32, @floatFromInt(y)) - cy;
            var x = min_x;
            while (x <= max_x) : (x += 1) {
                const dx = @as(f32, @floatFromInt(x)) - cx;
                const d2 = dx * dx + dy * dy;
                if (d2 <= r2) {
                    const dist = @sqrt(d2);
                    const edge = std.math.clamp(radius + 0.75 - dist, 0.0, 1.0);
                    const a: u8 = @intFromFloat(@as(f32, @floatFromInt(alpha)) * edge);
                    self.blendPixel(x, y, r, g, b, a);
                }
            }
        }
    }

    fn drawCircleOutline(self: *Canvas, cx: f32, cy: f32, radius: f32, thickness: f32, r: u8, g: u8, b: u8, alpha: u8) void {
        const half = thickness * 0.5;
        const outer = radius + half;
        const inner = @max(0.0, radius - half);

        const min_x = @max(0, @as(i32, @intFromFloat(@floor(cx - outer - 1))));
        const max_x = @min(self.w - 1, @as(i32, @intFromFloat(@ceil(cx + outer + 1))));
        const min_y = @max(0, @as(i32, @intFromFloat(@floor(cy - outer - 1))));
        const max_y = @min(self.h - 1, @as(i32, @intFromFloat(@ceil(cy + outer + 1))));

        var y = min_y;
        while (y <= max_y) : (y += 1) {
            const dy = @as(f32, @floatFromInt(y)) - cy;
            var x = min_x;
            while (x <= max_x) : (x += 1) {
                const dx = @as(f32, @floatFromInt(x)) - cx;
                const dist = @sqrt(dx * dx + dy * dy);
                if (dist >= inner - 1.0 and dist <= outer + 1.0) {
                    const d_ring = @abs(dist - radius);
                    const cov = std.math.clamp(half + 0.75 - d_ring, 0.0, 1.0);
                    const a: u8 = @intFromFloat(@as(f32, @floatFromInt(alpha)) * cov);
                    self.blendPixel(x, y, r, g, b, a);
                }
            }
        }
    }

    fn drawLine(self: *Canvas, x0: f32, y0: f32, x1: f32, y1: f32, thickness: f32, r: u8, g: u8, b: u8, alpha: u8) void {
        const dx = x1 - x0;
        const dy = y1 - y0;
        const len = @sqrt(dx * dx + dy * dy);
        if (len < 0.001) return;

        const steps: usize = @intFromFloat(@ceil(len * 1.5));
        const rad = thickness * 0.5;
        var i: usize = 0;
        while (i <= steps) : (i += 1) {
            const t = @as(f32, @floatFromInt(i)) / @as(f32, @floatFromInt(@max(1, steps)));
            self.fillCircle(x0 + dx * t, y0 + dy * t, rad, r, g, b, alpha);
        }
    }
};

fn keyDown(vk: i32) bool {
    return (GetAsyncKeyState(vk) & @as(i16, @bitCast(@as(u16, 0x8000)))) != 0;
}

pub fn main() !void {
    _ = SetProcessDPIAware();

    const hInstance = GetModuleHandleW(null);
    const class_name = std.unicode.utf8ToUtf16LeStringLiteral("ZigDesktopSnowOverlay");
    const win_name = std.unicode.utf8ToUtf16LeStringLiteral("Desktop Snow");

    const wc = WNDCLASSEXW{
        .lpfnWndProc = wndProc,
        .hInstance = hInstance,
        .lpszClassName = class_name,
    };
    if (RegisterClassExW(&wc) == 0) return error.RegisterClassFailed;

    const screen_w = GetSystemMetrics(SM_CXSCREEN);
    const screen_h = GetSystemMetrics(SM_CYSCREEN);

    const ex_style = WS_EX_LAYERED | WS_EX_TOPMOST | WS_EX_TOOLWINDOW | WS_EX_TRANSPARENT | WS_EX_NOACTIVATE;
    const hwnd = CreateWindowExW(
        ex_style,
        class_name,
        win_name,
        WS_POPUP,
        0,
        0,
        screen_w,
        screen_h,
        null,
        null,
        hInstance,
        null,
    ) orelse return error.CreateWindowFailed;

    _ = ShowWindow(hwnd, SW_SHOW);

    const hdc_mem = CreateCompatibleDC(null) orelse return error.CreateDCFailed;
    defer _ = DeleteDC(hdc_mem);

    var bmi = BITMAPINFO{
        .bmiHeader = .{
            .biSize = @sizeOf(BITMAPINFOHEADER),
            .biWidth = screen_w,
            .biHeight = -screen_h, // top-down DIB
            .biPlanes = 1,
            .biBitCount = 32,
            .biCompression = BI_RGB,
            .biSizeImage = 0,
            .biXPelsPerMeter = 0,
            .biYPelsPerMeter = 0,
            .biClrUsed = 0,
            .biClrImportant = 0,
        },
    };

    var bits_ptr: ?*u32 = null;
    const hbitmap = CreateDIBSection(hdc_mem, &bmi, DIB_RGB_COLORS, &bits_ptr, null, 0) orelse return error.CreateDIBFailed;
    defer _ = DeleteObject(hbitmap);

    const old_obj = SelectObject(hdc_mem, hbitmap);
    defer _ = SelectObject(hdc_mem, old_obj);

    const pixel_count: usize = @intCast(screen_w * screen_h);
    const pixels = @as([*]u32, @ptrCast(bits_ptr.?))[0..pixel_count];

    var canvas = Canvas{
        .pixels = pixels,
        .w = screen_w,
        .h = screen_h,
    };

    // Snowfall & ground drift state
    var prng = std.Random.DefaultPrng.init(0x5EED_2026);
    const rand = prng.random();

    const flake_count = 260;
    var flakes: [flake_count]Flake = undefined;
    for (&flakes) |*f| {
        f.* = .{
            .x = rand.float(f32) * @as(f32, @floatFromInt(screen_w)),
            .y = rand.float(f32) * @as(f32, @floatFromInt(screen_h)),
            .r = 1.5 + rand.float(f32) * 3.0,
            .vy = 35.0 + rand.float(f32) * 75.0,
            .sway_phase = rand.float(f32) * std.math.tau,
            .sway_speed = 0.8 + rand.float(f32) * 1.8,
            .alpha = @intFromFloat(130.0 + rand.float(f32) * 125.0),
        };
    }

    const ground_bins = 256;
    var snow_pile: [ground_bins]f32 = @splat(8.0);
    const bin_w = @as(f32, @floatFromInt(screen_w)) / @as(f32, @floatFromInt(ground_bins));

    // Stick man & snowball state
    var man_x: f32 = @as(f32, @floatFromInt(screen_w)) * 0.5;
    var facing: f32 = 1.0;
    var walk_phase: f32 = 0.0;

    var ball = Snowball{
        .x = man_x + 28.0,
        .radius = 10.0,
        .vx = 0.0,
        .angle = 0.0,
        .active = false,
    };

    const pt_zero = POINT{ .x = 0, .y = 0 };
    const pt_dst = POINT{ .x = 0, .y = 0 };
    const win_size = SIZE{ .cx = screen_w, .cy = screen_h };
    const blend = BLENDFUNCTION{
        .BlendOp = AC_SRC_OVER,
        .BlendFlags = 0,
        .SourceConstantAlpha = 255,
        .AlphaFormat = AC_SRC_ALPHA,
    };

    var last_tick = GetTickCount64();
    var elapsed: f32 = 0.0;

    var msg: MSG = undefined;
    outer: while (true) {
        while (PeekMessageW(&msg, null, 0, 0, PM_REMOVE) != 0) {
            if (msg.message == WM_QUIT) break :outer;
            _ = TranslateMessage(&msg);
            _ = DispatchMessageW(&msg);
        }

        if (keyDown(VK_ESCAPE)) break;

        const now = GetTickCount64();
        const dt_ms = @min(now - last_tick, 50);
        last_tick = now;
        const dt = @as(f32, @floatFromInt(dt_ms)) / 1000.0;
        elapsed += dt;

        // Input
        var move_dir: f32 = 0.0;
        if (keyDown(VK_LEFT) or keyDown(VK_A)) move_dir -= 1.0;
        if (keyDown(VK_RIGHT) or keyDown(VK_D)) move_dir += 1.0;
        const rolling = keyDown(VK_SPACE) or keyDown(VK_E);

        if (move_dir != 0.0) {
            facing = move_dir;
            walk_phase += dt * 11.0;
        }

        const speed: f32 = if (rolling) 145.0 else 210.0;
        man_x = std.math.clamp(man_x + move_dir * speed * dt, 40.0, @as(f32, @floatFromInt(screen_w)) - 40.0);

        // Snowball physics
        if (rolling) {
            if (!ball.active) {
                ball.active = true;
                ball.radius = 10.0;
                ball.x = man_x + facing * (ball.radius + 16.0);
                ball.vx = 0.0;
            }
            const target_x = man_x + facing * (ball.radius + 16.0);
            ball.x += (target_x - ball.x) * std.math.clamp(dt * 14.0, 0.0, 1.0);
            ball.x = std.math.clamp(ball.x, ball.radius + 8.0, @as(f32, @floatFromInt(screen_w)) - ball.radius - 8.0);

            const dx = move_dir * speed * dt;
            if (@abs(dx) > 0.001) {
                // Grow as it rolls and scoop from nearby snowdrifts
                const bin_idx: usize = std.math.clamp(@as(usize, @intFromFloat(ball.x / bin_w)), 0, ground_bins - 1);
                const scooped = @min(snow_pile[bin_idx] * 0.25, @abs(dx) * 0.08);
                snow_pile[bin_idx] = @max(2.0, snow_pile[bin_idx] - scooped);
                ball.radius = @min(95.0, ball.radius + @abs(dx) * 0.055 + scooped * 0.35);
                ball.angle += dx / @max(1.0, ball.radius);
            }
        } else if (ball.active) {
            // Coast slightly and settle
            ball.vx += facing * 40.0 * dt;
            ball.x += ball.vx * dt;
            ball.vx *= std.math.clamp(1.0 - dt * 3.5, 0.0, 1.0);
            ball.angle += (ball.vx * dt) / @max(1.0, ball.radius);
            if (@abs(ball.vx) < 2.0) {
                ball.vx = 0.0;
                ball.active = false;
            }
        }

        // Update falling snow
        const sw_f = @as(f32, @floatFromInt(screen_w));
        const sh_f = @as(f32, @floatFromInt(screen_h));
        for (&flakes) |*f| {
            f.y += f.vy * dt;
            f.x += (@sin(elapsed * f.sway_speed + f.sway_phase) * 28.0 + move_dir * 12.0) * dt;

            if (f.x < 0) f.x += sw_f;
            if (f.x >= sw_f) f.x -= sw_f;

            if (f.y >= sh_f - 4.0) {
                const bin_idx: usize = std.math.clamp(@as(usize, @intFromFloat(f.x / bin_w)), 0, ground_bins - 1);
                snow_pile[bin_idx] = @min(75.0, snow_pile[bin_idx] + 0.35);
                f.y = -6.0;
                f.x = rand.float(f32) * sw_f;
            }
        }

        // Render frame
        canvas.clear();

        // Falling snowflakes
        for (flakes) |f| {
            canvas.fillCircle(f.x, f.y, f.r, 245, 250, 255, f.alpha);
        }

        // Ground snowdrift
        var bx: usize = 0;
        while (bx < ground_bins) : (bx += 1) {
            const x0 = @as(f32, @floatFromInt(bx)) * bin_w;
            const h_pile = snow_pile[bx];
            const top_y = sh_f - h_pile;
            const ix0: i32 = @intFromFloat(x0);
            const ix1: i32 = @min(screen_w, @as(i32, @intFromFloat(x0 + bin_w + 1.0)));
            const iy0: i32 = @max(0, @as(i32, @intFromFloat(top_y)));
            var y = iy0;
            while (y < screen_h) : (y += 1) {
                var x = ix0;
                while (x < ix1) : (x += 1) {
                    canvas.blendPixel(x, y, 238, 246, 255, 225);
                }
            }
        }

        // Ground height under stick man
        const man_bin: usize = std.math.clamp(@as(usize, @intFromFloat(man_x / bin_w)), 0, ground_bins - 1);
        const ground_y = sh_f - snow_pile[man_bin];

        // Snowball
        if (ball.radius > 1.0) {
            const ball_cy = ground_y - ball.radius;
            canvas.fillCircle(ball.x, ball_cy, ball.radius, 242, 249, 255, 245);
            canvas.drawCircleOutline(ball.x, ball_cy, ball.radius, 2.0, 170, 200, 225, 190);
            // Rotation marks so rolling is obvious
            const mark_x = ball.x + @cos(ball.angle) * ball.radius * 0.55;
            const mark_y = ball_cy + @sin(ball.angle) * ball.radius * 0.55;
            canvas.fillCircle(mark_x, mark_y, @max(2.0, ball.radius * 0.14), 190, 215, 235, 180);
        }

        // Stick man
        const hip_y = ground_y - 24.0;
        const shoulder_y = hip_y - 28.0;
        const head_y = shoulder_y - 12.0;

        // Subtle dark outline/shadow for contrast over bright wallpapers
        const leg_swing = @sin(walk_phase) * (if (move_dir != 0.0) @as(f32, 14.0) else 2.0);
        canvas.drawLine(man_x, hip_y, man_x - leg_swing, ground_y, 4.0, 25, 32, 42, 235);
        canvas.drawLine(man_x, hip_y, man_x + leg_swing, ground_y, 4.0, 25, 32, 42, 235);
        canvas.drawLine(man_x, shoulder_y, man_x, hip_y, 4.5, 25, 32, 42, 240);

        // Arms reach toward the snowball when rolling
        const arm_target_x = if (rolling) ball.x - facing * (ball.radius * 0.4) else man_x + facing * 16.0;
        const arm_target_y = if (rolling) ground_y - ball.radius * 1.15 else shoulder_y + 12.0;
        canvas.drawLine(man_x, shoulder_y + 4.0, arm_target_x, arm_target_y, 3.8, 25, 32, 42, 235);

        // Head
        canvas.fillCircle(man_x, head_y, 10.0, 255, 255, 255, 230);
        canvas.drawCircleOutline(man_x, head_y, 10.0, 3.2, 25, 32, 42, 245);

        // Push to desktop
        _ = UpdateLayeredWindow(
            hwnd,
            null,
            &pt_dst,
            &win_size,
            hdc_mem,
            &pt_zero,
            0,
            &blend,
            ULW_ALPHA,
        );

        Sleep(16);
    }
}