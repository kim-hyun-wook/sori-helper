# ============================================================
#  강의 넘김 도우미 - 화면 자동 찾기 판 (2026-12-26)
#  ④ 창 맞추기: 크롬 강의 창을 화면(작업 영역)에 꽉 맞춰 놓고(아래 40px 여유, 크롬 기본 100% 배율),
#     그 창의 내용 영역만 1초마다 찍어서 읽습니다.
#  - "화면에서 자동으로 찾기" 버튼: 화면을 찍어 스스로 자리를 잡습니다.
#      ③ 빨간 X 옆 목차 버튼(줄 3개 아이콘) -> 눌러서 목차를 열고
#      ② 목차 목록의 다음 차시 줄(진행 막대가 부분만 찬 줄의 바로 아래 줄)
#      ① 영상 아래 재생바 오른쪽의 화살표(>)(< n / n > 짝의 오른쪽 화살표)
#      목차는 ②를 찾은 뒤 다시 닫고, 재생 중에는 열린 상태여야 자리가 맞으므로 다시 열어 둡니다.
#    못 찾으면 아무것도 누르지 않고 상태 줄에 이유를 보여 줍니다.
#  - ① ② ③ 수동 버튼은 그대로 대체 수단으로 남아 있습니다.
#  - 맨 위 바(회색 -> 남색 -> 초록): 끝까지 초록이 2초 이어지면 다음 강의 클릭
#  - 아래 재생바의 주황 점: 끝(98.5% 이상)에 닿으면 화살표(>) 한 번 클릭
#  - 못 찾으면 아무것도 누르지 않고 상태만 보여 줍니다.
# ============================================================

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

Add-Type -TypeDefinition @"
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;

public static class ClickHelper
{
    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool SetCursorPos(int X, int Y);

    [DllImport("user32.dll", SetLastError = true)]
    public static extern void mouse_event(uint dwFlags, uint dx, uint dy, uint dwData, UIntPtr dwExtraInfo);

    [DllImport("user32.dll")]
    public static extern bool SetProcessDPIAware();

    private const uint MOUSEEVENTF_LEFTDOWN = 0x0002;
    private const uint MOUSEEVENTF_LEFTUP = 0x0004;

    public static void Click(int x, int y)
    {
        SetCursorPos(x, y);
        Thread.Sleep(150);
        mouse_event(MOUSEEVENTF_LEFTDOWN, 0, 0, 0, UIntPtr.Zero);
        Thread.Sleep(50);
        mouse_event(MOUSEEVENTF_LEFTUP, 0, 0, 0, UIntPtr.Zero);
    }

    // 마우스를 그 자리로 옮기고 1픽셀 흔들어 '움직임' 이벤트를 띄운다 (영상 재생바 보이기용)
    public static void Hover(int x, int y)
    {
        SetCursorPos(x, y);
        Thread.Sleep(60);
        mouse_event(0x0001, 3, 0, 0, UIntPtr.Zero);
        Thread.Sleep(40);
        SetCursorPos(x, y);
        Thread.Sleep(40);
    }

    // 마우스 휠 돌리기: 양수 = 위로(이전 줄), 음수 = 아래로(다음 줄)
    public static void Wheel(int notches)
    {
        int n = Math.Abs(notches);
        for (int i = 0; i < n; i++)
        {
            mouse_event(0x0800, 0, 0, unchecked((uint)(notches > 0 ? 120 : -120)), UIntPtr.Zero);
            Thread.Sleep(110);
        }
    }

    public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);
    [DllImport("user32.dll")]
    public static extern bool EnumWindows(EnumWindowsProc cb, IntPtr lParam);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern int GetWindowText(IntPtr hWnd, StringBuilder sb, int n);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern int GetClassName(IntPtr hWnd, StringBuilder sb, int n);
    [DllImport("user32.dll")]
    public static extern bool IsWindowVisible(IntPtr hWnd);
    [DllImport("user32.dll")]
    public static extern bool IsZoomed(IntPtr hWnd);
    [DllImport("user32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    [DllImport("user32.dll")]
    public static extern bool GetWindowRect(IntPtr hWnd, out RECT r);
    [DllImport("user32.dll")]
    public static extern bool GetClientRect(IntPtr hWnd, out RECT r);
    [DllImport("user32.dll")]
    public static extern bool ClientToScreen(IntPtr hWnd, ref POINT p);
    [DllImport("user32.dll")]
    public static extern IntPtr MonitorFromWindow(IntPtr hWnd, int flags);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern bool GetMonitorInfo(IntPtr hMon, ref MONITORINFO mi);
    [DllImport("user32.dll")]
    public static extern bool SetWindowPos(IntPtr hWnd, IntPtr after, int x, int y, int cx, int cy, uint flags);
    [DllImport("user32.dll")]
    public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")]
    public static extern void keybd_event(byte bVk, byte bScan, uint dwFlags, UIntPtr dwExtraInfo);

    public static void ZoomReset(long handle)
    {
        try
        {
            IntPtr h = new IntPtr(handle);
            ShowWindow(h, 9);
            SetForegroundWindow(h);
            Thread.Sleep(300);
            byte VK_CONTROL = 0x11; byte VK_0 = 0x30;
            keybd_event(VK_CONTROL, 0, 0, UIntPtr.Zero);
            Thread.Sleep(60);
            keybd_event(VK_0, 0, 0, UIntPtr.Zero);
            Thread.Sleep(50);
            keybd_event(VK_0, 0, 2, UIntPtr.Zero);
            Thread.Sleep(50);
            keybd_event(VK_CONTROL, 0, 2, UIntPtr.Zero);
            Thread.Sleep(300);
        }
        catch { }
    }

    public static void ZoomOut(long handle, int steps)
    {
        try
        {
            IntPtr h = new IntPtr(handle);
            ShowWindow(h, 9);
            SetForegroundWindow(h);
            Thread.Sleep(350);
            byte VK_CONTROL = 0x11; byte VK_MINUS = 0xBD;
            keybd_event(VK_CONTROL, 0, 0, UIntPtr.Zero);
            Thread.Sleep(60);
            for (int i = 0; i < steps; i++)
            {
                keybd_event(VK_MINUS, 0, 0, UIntPtr.Zero);
                Thread.Sleep(40);
                keybd_event(VK_MINUS, 0, 2, UIntPtr.Zero);
                Thread.Sleep(220);
            }
            keybd_event(VK_CONTROL, 0, 2, UIntPtr.Zero);
            Thread.Sleep(300);
        }
        catch { }
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct RECT { public int Left; public int Top; public int Right; public int Bottom; }
    [StructLayout(LayoutKind.Sequential)]
    public struct POINT { public int X; public int Y; }
    [StructLayout(LayoutKind.Sequential)]
    public struct MONITORINFO { public int cbSize; public RECT rcMonitor; public RECT rcWork; public uint dwFlags; }

    public class WinDesc { public long Handle; public string Title; public string Cls; public int L; public int T; public int R; public int B; public bool Zoomed; }

    public static List<WinDesc> ListWindows()
    {
        List<WinDesc> list = new List<WinDesc>();
        EnumWindows(delegate(IntPtr h, IntPtr l)
        {
            try
            {
                if (!IsWindowVisible(h)) return true;
                StringBuilder sb = new StringBuilder(512);
                GetWindowText(h, sb, 512);
                string t = sb.ToString();
                if (t.Length == 0) return true;
                StringBuilder cb = new StringBuilder(256);
                GetClassName(h, cb, 256);
                string c = cb.ToString();
                if (!(c.StartsWith("Chrome_WidgetWin") || c.StartsWith("MozillaWindowClass"))) return true;
                RECT r;
                if (!GetWindowRect(h, out r)) return true;
                if (r.Right - r.Left < 200 || r.Bottom - r.Top < 200) return true;
                WinDesc d = new WinDesc();
                d.Handle = h.ToInt64(); d.Title = t; d.Cls = c;
                d.L = r.Left; d.T = r.Top; d.R = r.Right; d.B = r.Bottom; d.Zoomed = IsZoomed(h);
                list.Add(d);
            }
            catch { }
            return true;
        }, IntPtr.Zero);
        return list;
    }

    // returns: [winL, winT, winW, winH, cliL, cliT, cliW, cliH, moved]
    public static int[] FitWindow(long handle)
    {
        IntPtr hwnd = new IntPtr(handle);
        if (IsZoomed(hwnd)) ShowWindow(hwnd, 9);
        IntPtr mon = MonitorFromWindow(hwnd, 2);
        MONITORINFO mi = new MONITORINFO();
        mi.cbSize = Marshal.SizeOf(typeof(MONITORINFO));
        GetMonitorInfo(mon, ref mi);
        RECT wr = mi.rcWork;
        // Leave room under the window so the taskbar and the bottom arrow stay reachable
        wr.Bottom -= 40;
        wr.Right -= 8;
        RECT cur;
        GetWindowRect(hwnd, out cur);
        bool same = Math.Abs(cur.Left - wr.Left) <= 6 && Math.Abs(cur.Top - wr.Top) <= 6
                 && Math.Abs(cur.Right - wr.Right) <= 6 && Math.Abs(cur.Bottom - wr.Bottom) <= 6;
        int moved = 0;
        if (!same)
        {
            SetWindowPos(hwnd, IntPtr.Zero, wr.Left, wr.Top, wr.Right - wr.Left, wr.Bottom - wr.Top, 0x0010 | 0x0040);
            moved = 1;
            Thread.Sleep(400);
        }
        RECT w2; GetWindowRect(hwnd, out w2);
        RECT cr; GetClientRect(hwnd, out cr);
        POINT p = new POINT(); p.X = 0; p.Y = 0;
        ClientToScreen(hwnd, ref p);
        int[] res = new int[9];
        res[0] = w2.Left; res[1] = w2.Top; res[2] = w2.Right - w2.Left; res[3] = w2.Bottom - w2.Top;
        res[4] = p.X; res[5] = p.Y; res[6] = cr.Right - cr.Left; res[7] = cr.Bottom - cr.Top;
        res[8] = moved;
        return res;
    }
}
"@

[void][ClickHelper]::SetProcessDPIAware()

Add-Type -ReferencedAssemblies 'System.Drawing' -TypeDefinition @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public static class BarScanner
{
    public class Result
    {
        public int bg;
        public bool topFound; public int topY; public int topX0; public int topX1;
        public double topFill; public double topGreen; public double topBlue;
        public double topFillL; public double topFillR;
        public bool botFound; public int botY; public int botX0; public int botX1; public double botFill;
    }

    static bool IsNavy(int B, int G, int R, int bg)
    {
        int br = (B + G + R) / 3;
        return (B - R) >= 10 && (B - G) >= 5 && G <= 125 && br <= (bg * 62) / 100 && B >= 45;
    }
    static bool IsGreen(int B, int G, int R, int bg)
    {
        return (G - R) >= 25 && (G - B) >= 8 && G >= (bg * 40) / 100;
    }
    static bool IsGrey(int B, int G, int R, int bg)
    {
        int br = (B + G + R) / 3;
        int mx = Math.Max(R, Math.Max(G, B));
        int mn = Math.Min(R, Math.Min(G, B));
        return br >= (bg * 45) / 100 && br <= bg - 28 && (mx - mn) <= 45;
    }
    static bool IsOrange(int B, int G, int R)
    {
        int br = (B + G + R) / 3;
        return R >= 140 && (R - B) >= 45 && (R - G) >= 12 && (R - G) <= 150 && G >= B - 10 && br >= 60;
    }

    static bool IsTrack(byte[] p, int stride, int y, int x, int bg)
    {
        int i = y * stride + x * 3;
        int B = p[i], G = p[i + 1], R = p[i + 2];
        if (IsNavy(B, G, R, bg)) return true;
        if (IsGreen(B, G, R, bg)) return true;
        return IsGrey(B, G, R, bg);
    }

    static int LongestRun(byte[] p, int stride, int y, int xa, int xb, int bg, out int rs, out int re)
    {
        rs = -1; re = -1;
        int cs = -1, last = -1, bestS = -1, bestE = -1;
        for (int x = xa; x <= xb; x++)
        {
            bool hit = IsTrack(p, stride, y, x, bg);
            if (hit)
            {
                if (cs < 0) cs = x;
                last = x;
            }
            else if (cs >= 0 && x - last > 2)
            {
                if (last - cs > bestE - bestS) { bestS = cs; bestE = last; }
                cs = -1;
            }
        }
        if (cs >= 0 && last - cs > bestE - bestS) { bestS = cs; bestE = last; }
        if (bestS < 0) return 0;
        rs = bestS; re = bestE;
        return bestE - bestS + 1;
    }

    public static Result Measure(Bitmap bmp)
    {
        int w = bmp.Width, h = bmp.Height;
        Result res = new Result();
        Rectangle rect = new Rectangle(0, 0, w, h);
        BitmapData d = bmp.LockBits(rect, ImageLockMode.ReadOnly, PixelFormat.Format24bppRgb);
        int stride = d.Stride;
        byte[] p = new byte[stride * h];
        Marshal.Copy(d.Scan0, p, 0, p.Length);
        bmp.UnlockBits(d);

        // 배경 밝기 (90번째 백분위)
        int[] hist = new int[256];
        int ns = 0;
        for (int yy = 0; yy < h; yy += 7)
        {
            for (int xx = 0; xx < w; xx += 7)
            {
                int i = yy * stride + xx * 3;
                int br = (p[i] + p[i + 1] + p[i + 2]) / 3;
                hist[br]++; ns++;
            }
        }
        int acc = 0; int bg = 230;
        for (int v = 255; v >= 0; v--) { acc += hist[v]; if (acc >= ns / 10) { bg = v; break; } }
        res.bg = bg;

        // ---- 맨 위 바 ----
        int y0 = (int)(h * 0.06);
        int y1 = (int)(h * 0.45);
        if (y1 > h - 5) y1 = h - 5;
        int maxC = 4096;
        int[] cY = new int[maxC]; int[] cS = new int[maxC]; int[] cE = new int[maxC];
        int cn = 0;
        for (int y = y0; y <= y1; y++)
        {
            int rs, re;
            int L = LongestRun(p, stride, y, 0, w - 1, bg, out rs, out re);
            if (L >= (w * 15) / 100 && rs <= (w * 25) / 100 && L <= (w * 80) / 100 && cn < maxC)
            { cY[cn] = y; cS[cn] = rs; cE[cn] = re; cn++; }
        }
        int bestY = -1, bx0 = -1, bx1 = -1, bestL = 0, bestScore = -1;
        int k = 0;
        while (k < cn)
        {
            int j = k;
            while (j + 1 < cn && cY[j + 1] - cY[j] <= 2) j++;
            int th = cY[j] - cY[k] + 1;
            int maxTh = Math.Max(8, h / 50);
            if (th <= maxTh)
            {
                int s = cS[k], e = cE[k];
                for (int q = k; q <= j; q++) { if (cS[q] < s) s = cS[q]; if (cE[q] > e) e = cE[q]; }
                bool ok = true;
                int[] chk = new int[] { cY[k] - 3, cY[j] + 3 };
                for (int ci = 0; ci < 2; ci++)
                {
                    int yy = chk[ci];
                    if (yy < 0 || yy >= h) continue;
                    int bc = 0;
                    for (int x = s; x <= e; x++)
                    {
                        int i = yy * stride + x * 3;
                        int br2 = (p[i] + p[i + 1] + p[i + 2]) / 3;
                        if (br2 >= bg - 22) bc++;
                    }
                    if ((double)bc / (double)(e - s + 1) < 0.6) { ok = false; break; }
                }
                if (ok)
                {
                    int ym = cY[(k + j) / 2];
                    int rs2, re2;
                    int L2 = LongestRun(p, stride, ym, 0, w - 1, bg, out rs2, out re2);
                    if (L2 >= (w * 15) / 100 && rs2 >= 0)
                    {
                        int ncol = 0;
                        int ngrey = 0;
                        for (int x2 = rs2; x2 <= re2; x2++)
                        {
                            int i2 = ym * stride + x2 * 3;
                            int B2 = p[i2], G2 = p[i2 + 1], R2 = p[i2 + 2];
                            if (IsGreen(B2, G2, R2, bg) || IsNavy(B2, G2, R2, bg)) ncol++;
                            else if (IsGrey(B2, G2, R2, bg)) ngrey++;
                        }
                        // 진행 전(회색) 막대도 맨 위 바 후보로 받아들인다
                        bool isBar;

                        isBar = ((double)ncol / (double)L2 >= 0.45) || ((double)ngrey / (double)L2 >= 0.55);
                        // 실제로 차 있는(파랑/초록) 줄을 우선 고른다
                        if (isBar && ncol > bestScore) { bestScore = ncol; bestL = L2; bestY = ym; bx0 = rs2; bx1 = re2; }
                        else if (isBar && ncol == bestScore && L2 > bestL) { bestL = L2; bestY = ym; bx0 = rs2; bx1 = re2; }
                    }
                }
            }
            k = j + 1;
        }
        if (bestY >= 0 && bestL >= (w * 15) / 100)
        {
            int n = bx1 - bx0 + 1;
            int navy = 0, green = 0;
            for (int x = bx0; x <= bx1; x++)
            {
                int i = bestY * stride + x * 3;
                int B = p[i], G = p[i + 1], R = p[i + 2];
                if (IsGreen(B, G, R, bg)) green++;
                else if (IsNavy(B, G, R, bg)) navy++;
            }
            res.topFound = true; res.topY = bestY; res.topX0 = bx0; res.topX1 = bx1;
            res.topFill = (double)(navy + green) / (double)n;
            res.topGreen = (double)green / (double)n;
            res.topBlue = (double)navy / (double)n;
            // 왼쪽 절반(동영상 몫)만 따로 잰다
            int mid = bx0 + n / 2;
            int lf = 0;
            for (int x = bx0; x < mid; x++)
            {
                int i = bestY * stride + x * 3;
                int B = p[i], G = p[i + 1], R = p[i + 2];
                if (IsGreen(B, G, R, bg) || IsNavy(B, G, R, bg)) lf++;
            }
            res.topFillL = (double)lf / (double)(mid - bx0);
            // 오른쪽 절반(퀴즈 몫)도 따로 잰다
            int rf = 0;
            for (int x = mid; x <= bx1; x++)
            {
                int i = bestY * stride + x * 3;
                int B = p[i], G = p[i + 1], R = p[i + 2];
                if (IsGreen(B, G, R, bg) || IsNavy(B, G, R, bg)) rf++;
            }
            res.topFillR = (double)rf / (double)(bx1 - mid + 1);
        }

        // ---- 아래 재생바 (주황 점) ----
        int yS = (int)(h * 0.80);
        int xLim = (int)(w * 0.72);
        int dLevel = (bg * 42) / 100;
        bool[] vis = new bool[w * h];
        int maxArea = Math.Max(400, w / 4);
        int maxDim = Math.Max(20, (w * 3) / 100);
        int stackCap = maxArea * 4 + 64;
        int[] stk = new int[stackCap];
        int bestSpan = 0;

        for (int yy = yS; yy < h; yy++)
        {
            for (int xx = 0; xx < xLim; xx++)
            {
                int idx = yy * w + xx;
                if (vis[idx]) continue;
                int i0 = yy * stride + xx * 3;
                if (!IsOrange(p[i0], p[i0 + 1], p[i0 + 2])) continue;

                int sp = 0; stk[sp++] = idx; vis[idx] = true;
                int area = 0, sx = 0, sy = 0, minx = xx, maxx = xx, miny = yy, maxy = yy;
                bool tooBig = false;
                while (sp > 0)
                {
                    int cur = stk[--sp];
                    int cyy = cur / w; int cxx = cur % w;
                    area++; sx += cxx; sy += cyy;
                    if (cxx < minx) minx = cxx;
                    if (cxx > maxx) maxx = cxx;
                    if (cyy < miny) miny = cyy;
                    if (cyy > maxy) maxy = cyy;
                    for (int dy = -1; dy <= 1; dy++)
                    {
                        for (int dx = -1; dx <= 1; dx++)
                        {
                            int ny = cyy + dy; int nx = cxx + dx;
                            if (ny < yS || ny >= h || nx < 0 || nx >= xLim) continue;
                            int ni = ny * w + nx;
                            if (vis[ni]) continue;
                            int ii = ny * stride + nx * 3;
                            if (IsOrange(p[ii], p[ii + 1], p[ii + 2]))
                            {
                                vis[ni] = true;
                                if (sp < stackCap) stk[sp++] = ni;
                            }
                        }
                    }
                    if (area > maxArea) { tooBig = true; break; }
                }
                if (tooBig || area < 6) continue;
                int bw = maxx - minx + 1; int bh = maxy - miny + 1;
                if (bw > maxDim || bh > maxDim) continue;
                if ((double)area / (double)(bw * bh) < 0.30) continue;
                int cx = sx / area; int cy = sy / area;
                int r = bh / 2 + 3;
                if (cy - r < 0 || cy + r >= h) continue;
                int iA = (cy - r) * stride + cx * 3;
                int iB = (cy + r) * stride + cx * 3;
                if ((p[iA] + p[iA + 1] + p[iA + 2]) / 3 > dLevel) continue;
                if ((p[iB] + p[iB + 1] + p[iB + 2]) / 3 > dLevel) continue;

                // 오른쪽으로 재생바 끝까지
                int xe = cx + bw / 2;
                int x = cx + bw / 2 + 1; int gap = 0; int last = -1;
                while (x < w)
                {
                    int ii = cy * stride + x * 3;
                    int B = p[ii], G = p[ii + 1], R = p[ii + 2];
                    int br = (B + G + R) / 3;
                    bool org = IsOrange(B, G, R);
                    if (org || br > dLevel)
                    {
                        if (!org) last = x;
                        gap = 0;
                    }
                    else { gap++; if (gap > 4) break; }
                    x++;
                }
                if (last >= 0) xe = last;

                // 왼쪽으로 재생바 시작까지
                int xs = cx - bw / 2;
                x = cx - bw / 2 - 1; gap = 0; last = -1;
                while (x >= 0)
                {
                    int ii = cy * stride + x * 3;
                    int B = p[ii], G = p[ii + 1], R = p[ii + 2];
                    int br = (B + G + R) / 3;
                    bool org = IsOrange(B, G, R);
                    if (org || br > dLevel)
                    {
                        if (!org) last = x;
                        gap = 0;
                    }
                    else { gap++; if (gap > 4) break; }
                    x--;
                }
                if (last >= 0) xs = last;

                int span = xe - xs;
                if (span < (w * 8) / 100) continue;
                if (span > bestSpan)
                {
                    double f = (double)(cx - xs) / (double)span;
                    if (f < 0) f = 0;
                    if (f > 1) f = 1;
                    bestSpan = span;
                    res.botFound = true; res.botY = cy; res.botX0 = xs; res.botX1 = xe; res.botFill = f;
                }
            }
        }
        return res;
    }
}

public static class AutoFinder
{
    public class Dot
    {
        public bool Found;
        public int X; public int Y;
        public int X0; public int Y0; public int X1; public int Y1;
        public bool LeftFound;
        public int LeftX; public int LeftY;
        public string Note;
    }
    public class Row
    {
        public int BarY; public int X0; public int X1;
        public double Fill;
        public int ClickX; public int ClickY;
    }
    public class Toc
    {
        public bool Open;
        public Row[] Rows;
        public int Cur; public int Next; public int Pitch;
        public string Note;
    }

    static int Sat3(int b, int g, int r)
    {
        int mx = Math.Max(r, Math.Max(g, b));
        int mn = Math.Min(r, Math.Min(g, b));
        return mx - mn;
    }

    static byte[] Grab(Bitmap src, out int stride, out int w, out int h)
    {
        Bitmap b = src;
        bool own = false;
        if (src.PixelFormat != PixelFormat.Format24bppRgb)
        {
            b = new Bitmap(src.Width, src.Height, PixelFormat.Format24bppRgb);
            using (Graphics g = Graphics.FromImage(b)) { g.DrawImage(src, 0, 0, src.Width, src.Height); }
            own = true;
        }
        w = b.Width; h = b.Height;
        BitmapData d = b.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format24bppRgb);
        stride = d.Stride;
        byte[] p = new byte[stride * h];
        Marshal.Copy(d.Scan0, p, 0, p.Length);
        b.UnlockBits(d);
        if (own) b.Dispose();
        return p;
    }

    // 빨간 네모 닫기(X) 버튼: 채도 높은 빨강 덩어리
    public static Dot FindRedButton(Bitmap bmp)
    {
        Dot res = new Dot();
        int w, h, stride;
        byte[] p = Grab(bmp, out stride, out w, out h);
        int xa = (int)(w * 0.35), xb = (int)(w * 0.90);
        int ya = (int)(h * 0.015), yb = (int)(h * 0.20);
        if (xa < 0) xa = 0; if (xb > w - 1) xb = w - 1; if (ya < 0) ya = 0; if (yb > h - 1) yb = h - 1;
        int gw = xb - xa + 1, gh = yb - ya + 1;
        if (gw < 8 || gh < 8) return res;
        byte[] mask = new byte[gw * gh];
        for (int y = ya; y <= yb; y++)
        {
            for (int x = xa; x <= xb; x++)
            {
                int i = y * stride + x * 3;
                int b = p[i], g = p[i + 1], r = p[i + 2];
                if (r >= 185 && g <= 130 && b <= 130 && (r - g) >= 80 && (r - b) >= 80) mask[(y - ya) * gw + (x - xa)] = 1;
            }
        }
        int[] stack = new int[gw * gh];
        int[] bX0 = new int[64], bY0 = new int[64], bX1 = new int[64], bY1 = new int[64], bAr = new int[64];
        int bn = 0;
        for (int yy = 0; yy < gh; yy++)
        {
            for (int xx = 0; xx < gw; xx++)
            {
                int idx = yy * gw + xx;
                if (mask[idx] != 1) continue;
                int sp = 0; stack[sp++] = idx; mask[idx] = 2;
                int x0 = xx, x1 = xx, y0 = yy, y1 = yy, area = 0;
                while (sp > 0)
                {
                    int cur = stack[--sp];
                    int cy = cur / gw, cx = cur % gw;
                    area++;
                    if (cx < x0) x0 = cx; if (cx > x1) x1 = cx;
                    if (cy < y0) y0 = cy; if (cy > y1) y1 = cy;
                    for (int dy = -1; dy <= 1; dy++)
                    {
                        for (int dx = -1; dx <= 1; dx++)
                        {
                            int ny = cy + dy, nx = cx + dx;
                            if (ny < 0 || ny >= gh || nx < 0 || nx >= gw) continue;
                            int ni = ny * gw + nx;
                            if (mask[ni] == 1) { mask[ni] = 2; stack[sp++] = ni; }
                        }
                    }
                }
                if (bn < 64) { bX0[bn] = x0; bY0[bn] = y0; bX1[bn] = x1; bY1[bn] = y1; bAr[bn] = area; bn++; }
            }
        }
        int bestI = -1;
        for (int k = 0; k < bn; k++)
        {
            int bw = bX1[k] - bX0[k] + 1, bh = bY1[k] - bY0[k] + 1;
            if (bw < 14 || bw > 70 || bh < 14 || bh > 70) continue;
            if (bw * 10 < bh * 7 || bh * 10 < bw * 7) continue;
            if (bAr[k] < (bw * bh) / 10) continue;
            if (bestI < 0 || bY0[k] < bY0[bestI] || (bY0[k] == bY0[bestI] && bX0[k] > bX0[bestI])) bestI = k;
        }
        if (bestI >= 0)
        {
            res.Found = true;
            res.X0 = xa + bX0[bestI]; res.Y0 = ya + bY0[bestI];
            res.X1 = xa + bX1[bestI]; res.Y1 = ya + bY1[bestI];
            res.X = (res.X0 + res.X1) / 2; res.Y = (res.Y0 + res.Y1) / 2;
        }
        return res;
    }

    // 빨간 버튼 바로 오른쪽의 목차 버튼 아이콘(줄 3개 또는 X)
    public static Dot FindToggleNearRed(Bitmap bmp, Dot red)
    {
        Dot res = new Dot();
        if (red == null || !red.Found) return res;
        int w, h, stride;
        byte[] p = Grab(bmp, out stride, out w, out h);
        int xa = red.X1 + 4, xb = red.X1 + 100;
        int ya = red.Y0 - 18, yb = red.Y1 + 18;
        if (xb > w - 1) xb = w - 1; if (yb > h - 1) yb = h - 1; if (ya < 0) ya = 0;
        if (xa > xb) return res;
        int gw = xb - xa + 1, gh = yb - ya + 1;
        byte[] mask = new byte[gw * gh];
        for (int y = ya; y <= yb; y++)
        {
            for (int x = xa; x <= xb; x++)
            {
                int i = y * stride + x * 3;
                int b = p[i], g = p[i + 1], r = p[i + 2];
                int br = (b + g + r) / 3;
                if (br <= 185 && Sat3(b, g, r) <= 50) mask[(y - ya) * gw + (x - xa)] = 1;
            }
        }
        int[] stack = new int[gw * gh];
        for (int yy = 0; yy < gh; yy++)
        {
            for (int xx = 0; xx < gw; xx++)
            {
                int idx = yy * gw + xx;
                if (mask[idx] != 1) continue;
                int sp = 0; stack[sp++] = idx; mask[idx] = 2;
                int x0 = xx, x1 = xx, y0 = yy, y1 = yy, area = 0;
                while (sp > 0)
                {
                    int cur = stack[--sp];
                    int cy = cur / gw, cx = cur % gw;
                    area++;
                    if (cx < x0) x0 = cx; if (cx > x1) x1 = cx;
                    if (cy < y0) y0 = cy; if (cy > y1) y1 = cy;
                    for (int dy = -1; dy <= 1; dy++)
                    {
                        for (int dx = -1; dx <= 1; dx++)
                        {
                            int ny = cy + dy, nx = cx + dx;
                            if (ny < 0 || ny >= gh || nx < 0 || nx >= gw) continue;
                            int ni = ny * gw + nx;
                            if (mask[ni] == 1) { mask[ni] = 2; stack[sp++] = ni; }
                        }
                    }
                }
                int bw = x1 - x0 + 1, bh = y1 - y0 + 1;
                if (bw < 10 || bw > 52 || bh < 10 || bh > 52 || area < 25) continue;
                double fr = (double)area / (double)(bw * bh);
                if (fr < 0.05 || fr > 0.80) continue;
                res.Found = true;
                res.X0 = xa + x0; res.Y0 = ya + y0; res.X1 = xa + x1; res.Y1 = ya + y1;
                res.X = (res.X0 + res.X1) / 2; res.Y = (res.Y0 + res.Y1) / 2;
                return res;
            }
        }
        return res;
    }

    // 빨간 버튼을 못 봤을 때: 위쪽에서 가로줄 3개(목차 버튼, 닫힌 상태)를 찾는다
    public static Dot FindHamburger(Bitmap bmp)
    {
        Dot res = new Dot();
        int w, h, stride;
        byte[] p = Grab(bmp, out stride, out w, out h);
        int xa = (int)(w * 0.30), xb = (int)(w * 0.92);
        int ya = (int)(h * 0.01), yb = (int)(h * 0.16);
        if (xb > w - 1) xb = w - 1; if (yb > h - 1) yb = h - 1;
        int cap = 6000;
        int[] rY = new int[cap], rX0 = new int[cap], rX1 = new int[cap];
        int rn = 0;
        for (int y = ya; y <= yb && rn < cap; y++)
        {
            int x = xa;
            while (x <= xb && rn < cap)
            {
                int i = y * stride + x * 3;
                int b = p[i], g = p[i + 1], r = p[i + 2];
                if ((b + g + r) / 3 <= 185 && Sat3(b, g, r) <= 50)
                {
                    int sx = x;
                    while (x <= xb)
                    {
                        i = y * stride + x * 3; b = p[i]; g = p[i + 1]; r = p[i + 2];
                        if (!((b + g + r) / 3 <= 185 && Sat3(b, g, r) <= 50)) break;
                        x++;
                    }
                    int ex = x - 1;
                    int len = ex - sx + 1;
                    if (len >= 10 && len <= 44) { rY[rn] = y; rX0[rn] = sx; rX1[rn] = ex; rn++; }
                }
                else x++;
            }
        }
        int bestX = -1, bestY = -1;
        for (int a = 0; a < rn; a++)
        {
            for (int b2 = a + 1; b2 < rn; b2++)
            {
                int dy1 = rY[b2] - rY[a];
                if (dy1 < 3 || dy1 > 12) continue;
                if (Math.Abs(rX0[b2] - rX0[a]) > 3 || Math.Abs(rX1[b2] - rX1[a]) > 3) continue;
                for (int c = b2 + 1; c < rn; c++)
                {
                    int dy2 = rY[c] - rY[b2];
                    if (dy2 < 3 || dy2 > 12) continue;
                    if (Math.Abs(rX0[c] - rX0[a]) > 3 || Math.Abs(rX1[c] - rX1[a]) > 3) continue;
                    int cx = (rX0[a] + rX1[a]) / 2;
                    if (cx > bestX) { bestX = cx; bestY = (rY[a] + rY[c]) / 2; }
                }
            }
        }
        if (bestX >= 0) { res.Found = true; res.X = bestX; res.Y = bestY; }
        return res;
    }

    static bool IsTealPx(byte[] p, int stride, int x, int y)
    {
        int i = y * stride + x * 3;
        int b = p[i], g = p[i + 1], r = p[i + 2];
        return (b - r) >= 50 && (g - r) >= 40 && b >= 120;
    }
    static bool IsTrackPx(byte[] p, int stride, int x, int y)
    {
        int i = y * stride + x * 3;
        int b = p[i], g = p[i + 1], r = p[i + 2];
        int br = (b + g + r) / 3;
        return Sat3(b, g, r) <= 12 && br >= 188 && br <= 216;
    }
    static bool IsBarPx(byte[] p, int stride, int x, int y)
    {
        return IsTealPx(p, stride, x, y) || IsTrackPx(p, stride, x, y);
    }

    // 오른쪽 목차 목록: 카드마다 막대 줄(진행 바)을 찾아 줄 위치와 채움 정도를 읽는다
    public static Toc FindToc(Bitmap bmp)
    {
        Toc toc = new Toc();
        toc.Rows = new Row[0];
        toc.Cur = -1; toc.Next = -1; toc.Pitch = 0;
        int w, h, stride;
        byte[] p = Grab(bmp, out stride, out w, out h);
        int xa = (int)(w * 0.74), xb = w - 2;
        int ya = (int)(h * 0.06), yb = h - 1;
        if (xb <= xa) return toc;
        int maxLines = 500;
        int[] lY = new int[maxLines], lX0 = new int[maxLines], lX1 = new int[maxLines], lTeal = new int[maxLines];
        int ln = 0;
        for (int y = ya; y <= yb && ln < maxLines; y++)
        {
            int x = xa;
            int bestLen = 0, bestS = 0, bestE = 0, bestTeal = 0;
            while (x <= xb)
            {
                if (IsBarPx(p, stride, x, y))
                {
                    int s = x, e = x, teal = 0, gap = 0;
                    int xx = x;
                    while (xx <= xb)
                    {
                        if (IsBarPx(p, stride, xx, y))
                        {
                            if (IsTealPx(p, stride, xx, y)) teal++;
                            e = xx; gap = 0; xx++;
                        }
                        else if (gap < 2) { gap++; xx++; }
                        else break;
                    }
                    int len = e - s + 1;
                    if (len > bestLen) { bestLen = len; bestS = s; bestE = e; bestTeal = teal; }
                    x = xx;
                }
                else x++;
            }
            if (bestLen >= 60 && bestLen <= (int)(w * 0.40))
            {
                lY[ln] = y; lX0[ln] = bestS; lX1[ln] = bestE; lTeal[ln] = bestTeal; ln++;
            }
        }
        if (ln < 2) return toc;
        int maxBars = 80;
        int[] bY = new int[maxBars], bX0 = new int[maxBars], bX1 = new int[maxBars];
        double[] bF = new double[maxBars];
        int bn = 0;
        int i2 = 0;
        while (i2 < ln && bn < maxBars)
        {
            int j = i2;
            while (j + 1 < ln && lY[j + 1] - lY[j] <= 1 && Math.Abs(lX0[j + 1] - lX0[i2]) <= 12 && Math.Abs(lX1[j + 1] - lX1[i2]) <= 12) j++;
            int th = lY[j] - lY[i2] + 1;
            if (th >= 1 && th <= 10)
            {
                int m = (i2 + j) / 2;
                int len = lX1[m] - lX0[m] + 1;
                bY[bn] = (lY[i2] + lY[j]) / 2; bX0[bn] = lX0[m]; bX1[bn] = lX1[m];
                bF[bn] = (double)lTeal[m] / (double)len;
                if (bF[bn] > 1) bF[bn] = 1; if (bF[bn] < 0) bF[bn] = 0;
                bn++;
            }
            i2 = j + 1;
        }
        if (bn < 2) return toc;
        int[] diffs = new int[bn];
        int dn = 0;
        for (int k = 1; k < bn; k++)
        {
            int d = bY[k] - bY[k - 1];
            if (d >= 30 && d <= 260) diffs[dn++] = d;
        }
        if (dn == 0) return toc;
        Array.Sort(diffs, 0, dn);
        int pitch = diffs[dn / 2];
        bool[] keep = new bool[bn];
        keep[0] = true;
        int kept = 1;
        int lastKept = 0;
        for (int k = 1; k < bn; k++)
        {
            int d = bY[k] - bY[lastKept];
            double q = (double)d / (double)pitch;
            int qi = (int)Math.Round(q);
            if (qi >= 1 && qi <= 6 && Math.Abs(d - qi * pitch) <= (pitch * 3) / 10)
            {
                keep[k] = true; kept++; lastKept = k;
            }
        }
        if (kept < 2) return toc;
        Row[] rows = new Row[kept];
        int ri = 0;
        for (int k = 0; k < bn; k++)
        {
            if (!keep[k]) continue;
            Row rw = new Row();
            rw.BarY = bY[k]; rw.X0 = bX0[k]; rw.X1 = bX1[k]; rw.Fill = bF[k];
            rw.ClickX = (bX0[k] + bX1[k]) / 2;
            rw.ClickY = bY[k] - (pitch * 36) / 100;
            rows[ri++] = rw;
        }
        toc.Open = true;
        toc.Rows = rows;
        toc.Pitch = pitch;
        int cur = -1;
        for (int k = 0; k < rows.Length; k++)
        {
            if (rows[k].Fill >= 0.004 && rows[k].Fill < 0.97) cur = k;
        }
        if (cur < 0) { toc.Note = "보는 중인 줄은 막대가 0%로 보여서 자동으로 알 수 없음"; return toc; }
        if (cur + 1 >= rows.Length) { toc.Cur = cur; toc.Note = "지금 차시가 목록 맨 아래라 다음 줄이 안 보임"; return toc; }
        toc.Cur = cur; toc.Next = cur + 1;
        return toc;
    }

    // 영상 아래 재생바 오른쪽의 '>'(다음 쪽) 화살표: '< n / n >' 짝에서 오른쪽 화살표를 찾는다
    public static Dot FindArrow(Bitmap bmp)
    {
        Dot res = new Dot();
        int w, h, stride;
        byte[] p = Grab(bmp, out stride, out w, out h);
        int xa = (int)(w * 0.18), xb = (int)(w * 0.87);
        int ya = (int)(h * 0.55), yb = h - 2;
        if (xb > w - 1) xb = w - 1;
        if (yb <= ya || xb <= xa) return res;
        int gw = xb - xa + 1, gh = yb - ya + 1;
        byte[] mask = new byte[gw * gh];
        for (int y = ya; y <= yb; y++)
        {
            for (int x = xa; x <= xb; x++)
            {
                int i = y * stride + x * 3;
                int b = p[i], g = p[i + 1], r = p[i + 2];
                int br = (b + g + r) / 3;
                if (br >= 150 && Sat3(b, g, r) <= 60) mask[(y - ya) * gw + (x - xa)] = 1;
            }
        }
        int cap = 300000;
        int[] stack = new int[cap];
        int maxPx = 8000;
        int[] px = new int[maxPx], py = new int[maxPx];
        int maxC = 800;
        int[] cX0 = new int[maxC], cY0 = new int[maxC], cX1 = new int[maxC], cY1 = new int[maxC], cAr = new int[maxC];
        double[] cLS = new double[maxC], cRS = new double[maxC], cLM = new double[maxC], cRM = new double[maxC];
        int cn = 0;
        for (int yy = 0; yy < gh && cn < maxC; yy++)
        {
            for (int xx = 0; xx < gw && cn < maxC; xx++)
            {
                int idx = yy * gw + xx;
                if (mask[idx] != 1) continue;
                int sp = 0; stack[sp++] = idx; mask[idx] = 2;
                int x0 = xx, x1 = xx, y0 = yy, y1 = yy, area = 0, np = 0;
                bool big = false;
                while (sp > 0)
                {
                    int cur = stack[--sp];
                    int cy = cur / gw, cx = cur % gw;
                    area++;
                    if (!big)
                    {
                        if (np < maxPx) { px[np] = cx; py[np] = cy; np++; }
                        if (cx < x0) x0 = cx; if (cx > x1) x1 = cx;
                        if (cy < y0) y0 = cy; if (cy > y1) y1 = cy;
                        if (area > 7000) big = true;
                    }
                    for (int dy = -1; dy <= 1; dy++)
                    {
                        for (int dx = -1; dx <= 1; dx++)
                        {
                            int ny = cy + dy, nx = cx + dx;
                            if (ny < 0 || ny >= gh || nx < 0 || nx >= gw) continue;
                            int ni = ny * gw + nx;
                            if (mask[ni] == 1) { mask[ni] = 2; if (sp < cap) stack[sp++] = ni; }
                        }
                    }
                }
                if (big) continue;
                int bw = x1 - x0 + 1, bh = y1 - y0 + 1;
                if (bw < 4 || bw > 60 || bh < 8 || bh > 72 || area < 8) continue;
                int lx = x0 + (bw * 3 + 9) / 10 - 1;
                int rx = x1 - ((bw * 3 + 9) / 10 - 1);
                if (rx <= lx) continue;
                int lMin = 999999, lMax = -1, rMin = 999999, rMax = -1;
                double lSum = 0, rSum = 0; int lc = 0, rc = 0;
                for (int q2 = 0; q2 < np; q2++)
                {
                    int qx = px[q2], qy = py[q2];
                    if (qx <= lx) { if (qy < lMin) lMin = qy; if (qy > lMax) lMax = qy; lSum += qy; lc++; }
                    if (qx >= rx) { if (qy < rMin) rMin = qy; if (qy > rMax) rMax = qy; rSum += qy; rc++; }
                }
                if (lc == 0 || rc == 0) continue;
                cX0[cn] = x0; cY0[cn] = y0; cX1[cn] = x1; cY1[cn] = y1; cAr[cn] = area;
                cLS[cn] = (lMax - lMin + 1) / (double)bh;
                cRS[cn] = (rMax - rMin + 1) / (double)bh;
                cLM[cn] = (lSum / lc - y0) / (double)bh;
                cRM[cn] = (rSum / rc - y0) / (double)bh;
                cn++;
            }
        }
        if (cn == 0) return res;
        double bestScore = 0;
        int bi = -1; int bm = -1;
        for (int k = 0; k < cn; k++)
        {
            int bwR = cX1[k] - cX0[k] + 1, bhR = cY1[k] - cY0[k] + 1;
            if (bhR < 10) continue;
            double asp = (double)bhR / (double)bwR;
            if (asp < 0.8 || asp > 3.2) continue;
            if (cLS[k] < 0.72) continue;
            if (cRS[k] > 0.55 || cRS[k] < 0.10) continue;
            if (Math.Abs(cRM[k] - 0.5) > 0.22) continue;
            double fr = (double)cAr[k] / (double)(bwR * bhR);
            if (fr < 0.10 || fr > 0.65) continue;
            int cyR = (cY0[k] + cY1[k]) / 2; int cxR = (cX0[k] + cX1[k]) / 2;
            for (int m = 0; m < cn; m++)
            {
                if (m == k) continue;
                int bwL = cX1[m] - cX0[m] + 1, bhL = cY1[m] - cY0[m] + 1;
                if (bhL < 10) continue;
                double aspL = (double)bhL / (double)bwL;
                if (aspL < 0.8 || aspL > 3.2) continue;
                if (cRS[m] < 0.72) continue;
                if (cLS[m] > 0.55 || cLS[m] < 0.10) continue;
                if (Math.Abs(cLM[m] - 0.5) > 0.22) continue;
                double frL = (double)cAr[m] / (double)(bwL * bhL);
                if (frL < 0.10 || frL > 0.65) continue;
                int cyL = (cY0[m] + cY1[m]) / 2; int cxL = (cX0[m] + cX1[m]) / 2;
                if (cxL >= cxR) continue;
                int dx = cxR - cxL;
                if (dx < bhR * 2 || dx > bhR * 10) continue;
                if (Math.Abs(cyL - cyR) > Math.Max(8, bhR / 2)) continue;
                if (bhL * 10 < bhR * 6 || bhL * 10 > bhR * 16) continue;
                int mid = 0;
                for (int q3 = 0; q3 < cn; q3++)
                {
                    if (q3 == k || q3 == m) continue;
                    int cxm = (cX0[q3] + cX1[q3]) / 2; int cym = (cY0[q3] + cY1[q3]) / 2;
                    if (cxm > cxL + 3 && cxm < cxR - 3 && Math.Abs(cym - cyR) <= bhR) mid++;
                }
                if (mid < 1) continue;
                int gx0 = xa + cX0[m], gx1 = xa + cX1[k], gy = ya + cyR;
                if (gy < 0 || gy >= h) continue;
                if (gx1 > w - 1) gx1 = w - 1;
                int tot = 0, dark = 0;
                for (int gx = gx0; gx <= gx1; gx++)
                {
                    int i = gy * stride + gx * 3;
                    int br = (p[i] + p[i + 1] + p[i + 2]) / 3;
                    tot++; if (br < 135) dark++;
                }
                if (tot == 0) continue;
                double df = (double)dark / (double)tot;
                if (df < 0.40) continue;
                double score = bhR * (1.0 + df);
                if (score > bestScore) { bestScore = score; bi = k; bm = m; }
            }
        }
        if (bi >= 0)
        {
            res.Found = true;
            res.X = xa + (cX0[bi] + cX1[bi]) / 2;
            res.Y = ya + (cY0[bi] + cY1[bi]) / 2;
            res.X0 = xa + cX0[bi]; res.Y0 = ya + cY0[bi]; res.X1 = xa + cX1[bi]; res.Y1 = ya + cY1[bi];
            if (bm >= 0)
            {
                res.LeftFound = true;
                res.LeftX = xa + (cX0[bm] + cX1[bm]) / 2;
                res.LeftY = ya + (cY0[bm] + cY1[bm]) / 2;
            }
        }
        return res;
    }
}
"@

# ---------- 저장 값 ----------
$script:arrowX = $null
$script:arrowY = $null
$script:leftX = $null
$script:leftY = $null
$script:waitFill = $false
$script:backTried = $false
$script:afterArrow = $false
$script:page2 = $false
$script:leftStreak = 0
$script:stall = 0
$script:lastTop = -1
$script:nextX  = $null
$script:nextY  = $null
$script:nextGap = 0
$script:nextPending = $false
$script:tocX = $null
$script:tocY = $null
$script:needToc = $false
$script:captureMode = ''
$script:running = $false
$script:cool = 0
$script:armed = $true
$script:busy = $false
$script:cycle = 1
$script:arrowDone = $false
$script:greenStreak = 0
$script:fitDone = $false
$script:formPlaced = $false
$script:cliX = 0
$script:cliY = 0
$script:cliW = 0
$script:cliH = 0
$script:hwnd = [int64]0
$script:arrowAuto = $false
$script:autoBusy = $false

# ---------- 창 ----------
$form = New-Object System.Windows.Forms.Form
$form.Text = '강의 넘김 도우미'
$form.ClientSize = New-Object System.Drawing.Size(380, 336)
$form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedSingle
$form.MaximizeBox = $false
$form.TopMost = $true
$form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
$form.Font = New-Object System.Drawing.Font('Malgun Gothic', 9)

$btnArrow = New-Object System.Windows.Forms.Button
$btnArrow.Text = '① 화살표'
$btnArrow.Location = New-Object System.Drawing.Point(4, 4)
$btnArrow.Size = New-Object System.Drawing.Size(90, 26)
$form.Controls.Add($btnArrow)

$btnNext = New-Object System.Windows.Forms.Button
$btnNext.Text = '② 다음 강의'
$btnNext.Location = New-Object System.Drawing.Point(98, 4)
$btnNext.Size = New-Object System.Drawing.Size(90, 26)
$form.Controls.Add($btnNext)

$btnToc = New-Object System.Windows.Forms.Button
$btnToc.Text = '③ 목차'
$btnToc.Location = New-Object System.Drawing.Point(192, 4)
$btnToc.Size = New-Object System.Drawing.Size(90, 26)
$form.Controls.Add($btnToc)

$btnFit = New-Object System.Windows.Forms.Button
$btnFit.Text = '④ 창 맞추기'
$btnFit.Location = New-Object System.Drawing.Point(286, 4)
$btnFit.Size = New-Object System.Drawing.Size(90, 26)
$form.Controls.Add($btnFit)

$btnAuto = New-Object System.Windows.Forms.Button
$btnAuto.Text = '화면에서 자동으로 찾기 (화살표·목차·다음 줄)'
$btnAuto.Location = New-Object System.Drawing.Point(4, 34)
$btnAuto.Size = New-Object System.Drawing.Size(296, 28)
$form.Controls.Add($btnAuto)

$btnLeft = New-Object System.Windows.Forms.Button
$btnLeft.Text = '⑤ 왼쪽(<)'
$btnLeft.Location = New-Object System.Drawing.Point(302, 34)
$btnLeft.Size = New-Object System.Drawing.Size(74, 28)
$form.Controls.Add($btnLeft)

$lblAnchor = New-Object System.Windows.Forms.Label
$lblAnchor.Text = "화살표: 아직 안 함 · 목차 버튼: 아직 안 함`n다음 강의: 아직 안 함"
$lblAnchor.Location = New-Object System.Drawing.Point(8, 66)
$lblAnchor.Size = New-Object System.Drawing.Size(366, 44)
$form.Controls.Add($lblAnchor)

$lblWin = New-Object System.Windows.Forms.Label
$lblWin.Text = '강의 창: 아직 안 맞춤'
$lblWin.Location = New-Object System.Drawing.Point(8, 112)
$lblWin.AutoSize = $true
$form.Controls.Add($lblWin)

$lblTop = New-Object System.Windows.Forms.Label
$lblTop.Text = '맨 위 바: -'
$lblTop.Location = New-Object System.Drawing.Point(8, 130)
$lblTop.AutoSize = $true
$form.Controls.Add($lblTop)

$lblBot = New-Object System.Windows.Forms.Label
$lblBot.Text = '아래 재생바: -'
$lblBot.Location = New-Object System.Drawing.Point(8, 148)
$lblBot.AutoSize = $true
$form.Controls.Add($lblBot)

$btnStart = New-Object System.Windows.Forms.Button
$btnStart.Text = '시작'
$btnStart.Location = New-Object System.Drawing.Point(4, 170)
$btnStart.Size = New-Object System.Drawing.Size(186, 28)
$form.Controls.Add($btnStart)

$btnStop = New-Object System.Windows.Forms.Button
$btnStop.Text = '정지'
$btnStop.Location = New-Object System.Drawing.Point(194, 170)
$btnStop.Size = New-Object System.Drawing.Size(182, 28)
$btnStop.Enabled = $false
$form.Controls.Add($btnStop)

$lblStatus = New-Object System.Windows.Forms.Label
$lblStatus.Text = '준비됐습니다. ④ 창 맞추기부터 눌러 주세요.'
$lblStatus.Location = New-Object System.Drawing.Point(8, 204)
$lblStatus.Size = New-Object System.Drawing.Size(366, 124)
$form.Controls.Add($lblStatus)

# ---------- 도우미 함수 ----------
function Update-AnchorLabel {
    if ($null -ne $script:arrowX) { $a = "($($script:arrowX), $($script:arrowY))" } else { $a = '아직 안 함' }
    if ($null -ne $script:leftX) { $lf = "($($script:leftX), $($script:leftY))" } else { $lf = '아직 안 함' }
    if ($null -ne $script:tocX) { $t = "($($script:tocX), $($script:tocY))" } else { $t = '아직 안 함' }
    if ($null -ne $script:nextX) { $n = "($($script:nextX), $($script:nextY)) · 간격 $($script:nextGap)" } else { $n = '아직 안 함' }
    $lblAnchor.Text = "화살표: $a`n왼쪽(<): $lf · 목차 버튼: $t`n다음 강의: $n"
}

function In-Client([int]$x, [int]$y) {
    if (-not $script:fitDone) { return $false }
    return ($x -ge $script:cliX -and $x -le ($script:cliX + $script:cliW) -and $y -ge $script:cliY -and $y -le ($script:cliY + $script:cliH))
}

function Capture-Client {
    $bmp = New-Object System.Drawing.Bitmap($script:cliW, $script:cliH, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.CopyFromScreen($script:cliX, $script:cliY, 0, 0, $bmp.Size)
    $g.Dispose()
    return $bmp
}

function Set-AutoBusy([bool]$busy) {
    $script:autoBusy = $busy
    $btnArrow.Enabled = (-not $busy)
    $btnNext.Enabled = (-not $busy)
    $btnToc.Enabled = (-not $busy)
    $btnFit.Enabled = (-not $busy)
    $btnAuto.Enabled = (-not $busy)
    $btnLeft.Enabled = (-not $busy)
    $btnStart.Enabled = ((-not $busy) -and (-not $script:running))
    $btnStop.Enabled = $script:running
}

function Wait-Ui([int]$ms) {
    $until = [DateTime]::Now.AddMilliseconds($ms)
    while ([DateTime]::Now -lt $until) {
        [System.Windows.Forms.Application]::DoEvents()
        Start-Sleep -Milliseconds 40
    }
}

function Show-AutoText([string]$t) {
    $lblStatus.Text = $t
    $lblStatus.Refresh()
    [System.Windows.Forms.Application]::DoEvents()
}

# 화면을 찍어 화살표(>)·목차 버튼·다음 차시 줄을 스스로 찾아 자리를 잡는다
function Find-AnchorsAuto {
    if ($script:running -or $script:autoBusy) { return }
    if (-not $script:fitDone) {
        Show-AutoText '먼저 강의 창을 화면에 맞춥니다...'
        if (-not (Fit-LectureWindow)) { return }
        Wait-Ui 350
    }
    Set-AutoBusy $true
    $oldPos = [System.Windows.Forms.Cursor]::Position
    $foundArrow = $false
    $foundNext = $false
    $foundToc = $false
    $note = ''
    try {
        Show-AutoText '화면을 훑어 화살표와 목차를 찾습니다...'
        Wait-Ui 120
        $bmp = Capture-Client
        $red = [AutoFinder]::FindRedButton($bmp)
        $tog = $null
        if ($red.Found) { $tog = [AutoFinder]::FindToggleNearRed($bmp, $red) }
        if (($null -eq $tog) -or (-not $tog.Found)) { $tog = [AutoFinder]::FindHamburger($bmp) }
        $toc0 = [AutoFinder]::FindToc($bmp)
        $bmp.Dispose()

        if (($null -eq $tog) -or (-not $tog.Found)) {
            Show-AutoText '목차 버튼(빨간 X 옆 아이콘)을 찾지 못했습니다. 강의 화면 위쪽이 보이는지 확인해 주세요. 아무것도 누르지 않았습니다.'
            return
        }

        $toc = $toc0
        $togOpen = $null
        if (-not $toc0.Open) {
            # 목차가 닫혀 있으면 목차 버튼을 눌러 연다
            [ClickHelper]::Click($tog.X, $tog.Y)
            Show-AutoText '목차를 여는 중...'
            Wait-Ui 800
            $bmp = Capture-Client
            $red2 = [AutoFinder]::FindRedButton($bmp)
            if ($red2.Found) { $togOpen = [AutoFinder]::FindToggleNearRed($bmp, $red2) }
            if (($null -eq $togOpen) -or (-not $togOpen.Found)) { $togOpen = [AutoFinder]::FindHamburger($bmp) }
            $toc = [AutoFinder]::FindToc($bmp)
            $bmp.Dispose()
            if (-not $toc.Open) {
                [ClickHelper]::Click($tog.X, $tog.Y)
                Wait-Ui 400
                Show-AutoText '목차 버튼은 찾았지만 눌러도 목차 목록이 나타나지 않았습니다. 원래대로 닫아 두었습니다. 아무것도 누르지 않고 멈춥니다.'
                return
            }
        } else {
            # 이미 열려 있음: 열린 상태의 목차 버튼 자리를 지금 화면에서 다시 잰다
            $bmp = Capture-Client
            $red2 = [AutoFinder]::FindRedButton($bmp)
            if ($red2.Found) { $togOpen = [AutoFinder]::FindToggleNearRed($bmp, $red2) }
            if (($null -eq $togOpen) -or (-not $togOpen.Found)) { $togOpen = $tog }
            $bmp.Dispose()
        }

        if ($toc.Open -and $toc.Next -ge 0) {
            $row = $toc.Rows[$toc.Next]
            $script:nextX = $script:cliX + $row.ClickX
            $script:nextY = $script:cliY + $row.ClickY
            $script:nextGap = $toc.Pitch
            $script:nextPending = $false
            Save-State
            $foundNext = $true
        } elseif ($toc.Open) {
            $note = '다음 차시 줄을 목차에서 찾지 못했습니다(' + $toc.Note + ').'
        } else {
            $note = '목차 목록을 읽지 못했습니다.'
        }
        Update-AnchorLabel

        # 화살표: 마우스를 영상 위로 올려 아래 재생바를 띄운 뒤 찾는다
        $hx = $script:cliX + [int]($script:cliW * 0.40)
        $hy = $script:cliY + [int]($script:cliH * 0.62)
        [ClickHelper]::Hover($hx, $hy)
        Show-AutoText '영상 아래 재생바를 띄워 화살표를 찾는 중...'
        Wait-Ui 650
        $bmpA = Capture-Client
        $arr = [AutoFinder]::FindArrow($bmpA)
        $bmpA.Dispose()
        [void][ClickHelper]::SetCursorPos($oldPos.X, $oldPos.Y)
        if ($arr.Found) {
            $script:arrowX = $script:cliX + $arr.X
            $script:arrowY = $script:cliY + $arr.Y
            $script:arrowAuto = $true
            $foundArrow = $true
            if ($arr.LeftFound) {
                $script:leftX = $script:cliX + $arr.LeftX
                $script:leftY = $script:cliY + $arr.LeftY
            }
        }

        # ②를 찾았으니 목차를 다시 닫고, 닫힌 상태의 목차 버튼 자리를 잰다
        if (($null -ne $togOpen) -and $togOpen.Found) {
            [ClickHelper]::Click($togOpen.X, $togOpen.Y)
            Wait-Ui 650
        }
        $bmpC = Capture-Client
        $redC = [AutoFinder]::FindRedButton($bmpC)
        $togC = $null
        if ($redC.Found) { $togC = [AutoFinder]::FindToggleNearRed($bmpC, $redC) }
        if (($null -eq $togC) -or (-not $togC.Found)) { $togC = [AutoFinder]::FindHamburger($bmpC) }
        $bmpC.Dispose()
        if (($null -ne $togC) -and $togC.Found) {
            $script:tocX = $script:cliX + $togC.X
            $script:tocY = $script:cliY + $togC.Y
            $foundToc = $true
        }
        # 재생 중에는 목차가 열려 있어야 ②와 화살표 자리가 맞으므로 다시 열어 둔다
        if (($null -ne $togC) -and $togC.Found) {
            [ClickHelper]::Click($togC.X, $togC.Y)
            Wait-Ui 750
            $bmpV = Capture-Client
            $tocV = [AutoFinder]::FindToc($bmpV)
            $bmpV.Dispose()
            if (-not $tocV.Open) { $note = $note + ' 목차를 다시 열지 못했습니다. ③ 목차 버튼 자리를 확인해 주세요.' }
        }
        Update-AnchorLabel

        $parts = @()
        if ($foundArrow) { $parts += '화살표 찾음' } else { $parts += '화살표 못 찾음(재생바의 < > 표시가 안 보임)' }
        if ($foundNext) { $parts += "다음 줄 찾음 (간격 $($toc.Pitch))" } else { $parts += '다음 줄 못 찾음' }
        if ($foundToc) { $parts += '목차 버튼 찾음' } else { $parts += '목차 버튼 못 찾음' }
        $msg = '자동으로 찾기 끝: ' + ($parts -join ' / ')
        if ($note -ne '') { $msg = $msg + "`n$note" }
        if (-not $foundNext) { $msg = $msg + "`n② 다음 강의를 누른 뒤 지금 보는 줄, 그 아래 줄 차례로 찍어 주세요. 한 번 잡으면 다음부터는 기억합니다." }
        if (-not $foundArrow) { $msg = $msg + "`n① 은 ① 버튼으로 직접 잡아 주세요." }
        Show-AutoText $msg
    } catch {
        Show-AutoText ('자동 찾기 오류: ' + $_.Exception.Message)
    } finally {
        try { [void][ClickHelper]::SetCursorPos($oldPos.X, $oldPos.Y) } catch { }
        Set-AutoBusy $false
    }
}

function Fit-LectureWindow {
    try {
        $wins = [ClickHelper]::ListWindows()
    } catch {
        $lblStatus.Text = '창 목록 오류: ' + $_.Exception.Message
        return $false
    }
    if ($null -eq $wins -or $wins.Count -eq 0) {
        $lblWin.Text = '강의 창: 크롬 창을 못 찾음'
        $lblStatus.Text = '강의 창을 못 찾았습니다. 크롬으로 강의 화면을 연 뒤 ④ 를 다시 눌러 주세요.'
        return $false
    }
    $best = $null
    $bestScore = -1
    foreach ($w in $wins) {
        $area = ([int64]($w.R - $w.L)) * ([int64]($w.B - $w.T))
        $score = 0
        if ($w.Title -match '차시|스크래치|강의|학습|nurijob|누리잡|SW코딩|LMS|온라인|수강') { $score = $score + 100 }
        if ($area -ge 1200000) { $score = $score + 50 } elseif ($area -ge 450000) { $score = $score + 20 }
        if ($score -gt $bestScore) { $bestScore = $score; $best = $w }
    }
    $bare = 0
    if ($null -ne $best) { $bare = ([int64]($best.R - $best.L)) * ([int64]($best.B - $best.T)) }
    if ($null -eq $best -or $bare -lt 400000) {
        $lblWin.Text = ("강의 창: 찾지 못함 (창 $($wins.Count)개)")
        $lblStatus.Text = '작은 창만 있어 강의 창으로 고르지 못했습니다. 크롬 강의 창을 띄워 주세요.'
        return $false
    }
    $r = [ClickHelper]::FitWindow([int64]$best.Handle)
    # 누리잡은 Ctrl 키를 감지해 경고창을 띄우므로 배율 조절(Ctrl+0, Ctrl+-)은 하지 않는다
    $script:hwnd = [int64]$best.Handle
    $script:cliX = $r[4]; $script:cliY = $r[5]; $script:cliW = $r[6]; $script:cliH = $r[7]
    $script:fitDone = $true
    $lblWin.Text = "강의 창: ($($r[0]), $($r[1])) $($r[2])×$($r[3]) · 내용 $($r[6])×$($r[7])"
    if ($r[8] -eq 1) {
        $script:arrowX = $null; $script:arrowY = $null
        $script:leftX = $null; $script:leftY = $null
        $script:arrowAuto = $false
        $script:nextX = $null; $script:nextY = $null; $script:nextGap = 0; $script:nextPending = $false
        $script:tocX = $null; $script:tocY = $null
        Update-AnchorLabel
        $fx = $script:cliX + 4; $fy = $script:cliY + 2
        $form.Location = New-Object System.Drawing.Point($fx, $fy)
        $script:formPlaced = $true
        $lblStatus.Text = "창을 화면에 맞췄습니다. 이제 화면에서 자동으로 찾기를 누르거나, ① ② ③ 자리를 직접 잡고 시작을 눌러 주세요."
    } elseif ($script:cliW -lt 700 -or $script:cliH -lt 500) {
        $lblStatus.Text = "강의 창 내용이 너무 작습니다 ($($r[6])×$($r[7])). 창을 키운 뒤 ④ 를 다시 눌러 주세요."
        return $false
    } else {
        if (-not $script:formPlaced) {
            $fx = $script:cliX + 4; $fy = $script:cliY + 2
            $form.Location = New-Object System.Drawing.Point($fx, $fy)
            $script:formPlaced = $true
        }
        $lblStatus.Text = "강의 창 위치 확인: ($($r[0]), $($r[1])) $($r[2])×$($r[3]) · 내용 $($r[6])×$($r[7])"
    }
    return $true
}

# ---------- 클릭 ----------
function Do-Arrow {
    Write-Log ('ACTION arrow cycle=' + $script:cycle)
    [ClickHelper]::Click($script:arrowX, $script:arrowY)
    $script:cool = 20
    $script:armed = $false
    $script:arrowDone = $true
    $script:afterArrow = $true
    $script:page2 = $true
    $script:leftStreak = 0
    $script:stall = 0
    $script:lastTop = -1
    $lblStatus.Text = '화살표를 눌렀습니다. 화면이 넘어가는 동안 기다립니다...'
}

function Do-Left {
    Write-Log ('ACTION left cycle=' + $script:cycle)
    [ClickHelper]::Click($script:leftX, $script:leftY)
    $script:cool = 20
    $script:armed = $false
    $script:arrowDone = $true
    $script:afterArrow = $false
    $script:waitFill = $true
    $script:backTried = $true
    $script:greenStreak = 0
    $script:needToc = $false
    $lblStatus.Text = '맨 위 바가 덜 차 있어 왼쪽 화살표(<)로 돌아갑니다. 다 찰 때까지 기다립니다...'
}

function Find-NextRowNow {
    # 매번 화면의 목차를 새로 읽어 '지금 보는 줄'(100%가 아닌 맨 위 줄)의 바로 아래 줄을 찾는다.
    # 강의가 넘어가면 목차가 저절로 굴러가므로, 저장해 둔 자리 대신 이 자리를 쓴다.
    try {
        $bmp = New-Object System.Drawing.Bitmap($script:cliW, $script:cliH, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.CopyFromScreen($script:cliX, $script:cliY, 0, 0, $bmp.Size)
        $g.Dispose()
        $t = [AutoFinder]::FindToc($bmp)
        $bmp.Dispose()
        if (-not $t.Open -or $t.Rows.Length -lt 2) { return $null }
        $cur = -1
        for ($k = 0; $k -lt $t.Rows.Length; $k++) {
            if ($t.Rows[$k].Fill -lt 0.97) { $cur = $k; break }
        }
        if ($cur -lt 0 -or ($cur + 1) -ge $t.Rows.Length) { return $null }
        $r = $t.Rows[$cur + 1]
        $res = @{}
        $res.X = $script:cliX + $r.ClickX
        $res.Y = $script:cliY + $r.ClickY
        $res.Pitch = $t.Pitch
        return $res
    } catch { return $null }
}

function Do-Next {
    $nx = $script:nextX
    $ny = $script:nextY
    $nr = Find-NextRowNow
    if ($null -ne $nr) {
        $nx = $nr.X; $ny = $nr.Y
        $script:nextX = $nx; $script:nextY = $ny; $script:nextGap = $nr.Pitch
    }
    if (($null -eq $nx) -or (-not (In-Client $nx $ny))) {
        $lblStatus.Text = '다음 강의 줄을 찾지 못해 누르지 않았습니다. 목차가 열려 있는지 보고 다시 시도합니다.'
        $script:needToc = $true
        return
    }
    [ClickHelper]::Click($nx, $ny)
    Save-State
    $script:cycle = $script:cycle + 1
    $script:cool = 10
    $script:armed = $false
    $script:arrowDone = $false
    $script:afterArrow = $false
    $script:waitFill = $false
    $script:backTried = $false
    $script:page2 = $false
    $script:stall = 0
    $script:lastTop = -1
    $script:needToc = $true
    $script:greenStreak = 0
    Update-AnchorLabel
    $lblStatus.Text = '다음 강의를 눌렀습니다. 불러오는 동안 기다립니다...'
}

# 목차 목록 위에서 마우스 휠을 돌린다 (양수 = 위로, 음수 = 아래로)
function Scroll-TocList([int]$notches) {
    $px = $script:cliX + [int]($script:cliW * 0.90)
    $py = $script:cliY + [int]($script:cliH * 0.55)
    [ClickHelper]::Hover($px, $py)
    Start-Sleep -Milliseconds 150
    [ClickHelper]::Wheel($notches)
    Start-Sleep -Milliseconds 450
}

# 맨 위 바가 끝까지 차면: 목차를 열고 목록을 맨 위로 올린 뒤 아래로 굴리며
# 첫 미완료 줄(다음 차시)을 찾아 누른다
function Move-NextByScan {
    $script:busy = $true
    try {
        $bmp = Capture-Client
        $t = [AutoFinder]::FindToc($bmp)
        $h = [AutoFinder]::FindHamburger($bmp)
        $bmp.Dispose()
        if (-not $t.Open) {
            $tx = $null; $ty = $null
            if (($null -ne $h) -and $h.Found) { $tx = $script:cliX + $h.X; $ty = $script:cliY + $h.Y }
            elseif ($null -ne $script:tocX) { $tx = $script:tocX; $ty = $script:tocY }
            if ($null -eq $tx) {
                $lblStatus.Text = '목차 버튼을 찾지 못했습니다. 자동으로 찾기를 눌러 주세요. (누르지 않음)'
                return $false
            }
            [ClickHelper]::Click($tx, $ty)
            Wait-Ui 1000
            $bmp = Capture-Client
            $t = [AutoFinder]::FindToc($bmp)
            $bmp.Dispose()
            if ((-not $t.Open) -and ($null -ne $script:tocX) -and ($script:tocX -ne $tx)) {
                [ClickHelper]::Click($script:tocX, $script:tocY)
                Wait-Ui 1000
                $bmp = Capture-Client
                $t = [AutoFinder]::FindToc($bmp)
                $bmp.Dispose()
            }
            if (-not $t.Open) {
                $lblStatus.Text = '목차를 열지 못해 다음 차시를 찾지 못했습니다. (누르지 않음)'
                return $false
            }
        }
        $lblStatus.Text = '목차에서 다음 차시를 찾는 중...'
        $lblStatus.Refresh()
        [System.Windows.Forms.Application]::DoEvents()
        $hit = $null
        $pitch = 0
        $lastSig = ''
        $sameStreak = 0
        $dir = 0
        for ($n = 0; $n -lt 40; $n++) {
            $bmp = Capture-Client
            $t = [AutoFinder]::FindToc($bmp)
            $bmp.Dispose()
            $sig = ''
            if ($t.Open -and $t.Rows.Length -gt 0) {
                $pitch = $t.Pitch
                foreach ($r in $t.Rows) { $sig += ('{0:0.00};' -f $r.Fill) }
                # 기준 줄: 진행 중(덜 찬) 줄이 보이면 그 줄, 없으면 100% 찬 줄 중 맨 아래 줄
                $cur = -1
                for ($k = 0; $k -lt $t.Rows.Length; $k++) {
                    if (($t.Rows[$k].Fill -ge 0.004) -and ($t.Rows[$k].Fill -lt 0.97)) { $cur = $k }
                }
                if ($cur -lt 0) {
                    for ($k = 0; $k -lt $t.Rows.Length; $k++) {
                        if ($t.Rows[$k].Fill -ge 0.97) { $cur = $k }
                    }
                }
                if ($cur -ge 0) {
                    # 기준 줄 아래로 100%가 아닌 첫 줄을 누른다 (100% 찬 줄은 건너뛴다)
                    for ($k = $cur + 1; $k -lt $t.Rows.Length; $k++) {
                        if ($t.Rows[$k].Fill -lt 0.97) { $hit = $t.Rows[$k]; break }
                    }
                    if ($null -ne $hit) { break }
                    $dir = -4
                } elseif ($dir -eq 0) {
                    $dir = 4
                }
            }
            if ($dir -lt 0) {
                if ($sig -eq $lastSig) { $sameStreak = $sameStreak + 1 } else { $sameStreak = 0; $lastSig = $sig }
                if ($sameStreak -ge 2) {
                    $lblStatus.Text = '마지막 차시입니다. 다음 강의가 없어 여기서 멈춥니다.'
                    Stop-Run
                    return $false
                }
            }
            $lblStatus.Text = ("목록을 굴리며 다음 차시를 찾는 중... ({0})" -f ($n + 1))
            $lblStatus.Refresh()
            [System.Windows.Forms.Application]::DoEvents()
            Scroll-TocList $dir
        }
        if ($null -eq $hit) {
            $lblStatus.Text = '목록 끝까지 훑었지만 다음 차시 줄을 찾지 못했습니다. (누르지 않음)'
            return $false
        }
        $cx = $script:cliX + $hit.ClickX
        $cy = $script:cliY + $hit.ClickY
        $script:nextX = $cx; $script:nextY = $cy; $script:nextGap = $pitch
        Save-State
        Write-Log ('ACTION next cycle=' + $script:cycle + ' click=' + $cx + ',' + $cy)
        [ClickHelper]::Click($cx, $cy)
        $script:cycle = $script:cycle + 1
        $script:cool = 10
        $script:armed = $false
        $script:arrowDone = $false
        $script:afterArrow = $false
        $script:waitFill = $false
        $script:backTried = $false
        $script:needToc = $false
        $script:greenStreak = 0
        Update-AnchorLabel
        $lblStatus.Text = '다음 강의를 눌렀습니다. 불러오는 동안 기다립니다...'
        return $true
    } catch {
        $lblStatus.Text = '다음 차시 찾기 오류: ' + $_.Exception.Message
        return $false
    } finally {
        $script:busy = $false
    }
}

# ---------- 자리 기억하기 ----------
function Save-State {
    try {
        $p = Join-Path $PSScriptRoot '강의넘김_자리.txt'
        if ($null -ne $script:nextX) { [System.IO.File]::WriteAllText($p, "$($script:nextX)|$($script:nextY)|$($script:nextGap)") }
    } catch { }
}
function Load-State {
    try {
        $p = Join-Path $PSScriptRoot '강의넘김_자리.txt'
        if (Test-Path $p) {
            $a = ([System.IO.File]::ReadAllText($p)).Trim().Split('|')
            if ($a.Length -ge 3) {
                $script:nextX = [int]$a[0]; $script:nextY = [int]$a[1]; $script:nextGap = [int]$a[2]
            }
        }
    } catch { }
}

# ---------- 자리 잡기 ----------
function Start-Capture($mode) {
    if ($script:running) { return }
    if (-not $script:fitDone) {
        $lblStatus.Text = '먼저 ④ 창 맞추기를 눌러 강의 창을 맞춰 주세요.'
        return
    }
    $script:captureMode = $mode
    for ($i = 3; $i -ge 1; $i--) {
        $lblStatus.Text = "$i" + '초... 마우스를 그 자리에 두세요.'
        $lblStatus.Refresh()
        [System.Windows.Forms.Application]::DoEvents()
        Start-Sleep -Milliseconds 1000
    }
    try {
        $p = [System.Windows.Forms.Cursor]::Position
        $onForm = $form.Bounds.Contains($p)
        if ($script:captureMode -eq 'arrow') {
            if ($onForm -or (-not (In-Client $p.X $p.Y))) {
                $lblStatus.Text = '도우미 창 위이거나 강의 창 밖입니다. 강의 창 안 화살표(>) 위에 두고 다시 눌러 주세요.'
            } else {
                $script:arrowX = $p.X
                $script:arrowY = $p.Y
                $script:arrowAuto = $false
                Update-AnchorLabel
                $lblStatus.Text = '화살표 자리를 저장했습니다.'
            }
        } elseif ($script:captureMode -eq 'left') {
            if ($onForm -or (-not (In-Client $p.X $p.Y))) {
                $lblStatus.Text = '도우미 창 위이거나 강의 창 밖입니다. 재생바 오른쪽의 왼쪽 화살표(<) 위에 두고 다시 눌러 주세요.'
            } else {
                $script:leftX = $p.X
                $script:leftY = $p.Y
                Update-AnchorLabel
                $lblStatus.Text = '왼쪽 화살표(<) 자리를 저장했습니다.'
            }
        } elseif ($script:captureMode -eq 'toc') {
            if ($onForm -or (-not (In-Client $p.X $p.Y))) {
                $lblStatus.Text = '도우미 창 위이거나 강의 창 밖입니다. 강의 창 안 목차 버튼 위에 두고 다시 눌러 주세요.'
            } else {
                $script:tocX = $p.X
                $script:tocY = $p.Y
                Update-AnchorLabel
                $lblStatus.Text = '목차 버튼 자리를 저장했습니다.'
            }
        } else {
            if ($onForm -or (-not (In-Client $p.X $p.Y))) {
                $lblStatus.Text = '도우미 창 위이거나 강의 창 밖입니다. 강의 창 안 목차 줄 위에 두고 다시 눌러 주세요.'
            } elseif (-not $script:nextPending) {
                $script:nextX = $p.X
                $script:nextY = $p.Y
                $script:nextPending = $true
                Update-AnchorLabel
                $lblStatus.Text = '② 를 한 번 더 누르고, 그 다음 줄(한 칸 아래)에 마우스를 두세요.'
            } else {
                $gap = $p.Y - $script:nextY
                $script:nextPending = $false
                if ($gap -lt 15 -or $gap -gt 300) {
                    $script:nextX = $null
                    $script:nextY = $null
                    $script:nextGap = 0
                    Update-AnchorLabel
                    $lblStatus.Text = '줄 간격이 이상합니다. ② 를 다시 눌러 한 칸 아래 줄에 두세요.'
                } else {
                    $script:nextGap = $gap
                    Update-AnchorLabel
                    Save-State
                    $lblStatus.Text = "다음 강의 자리를 저장했습니다. 줄 간격 $gap 픽셀."
                }
            }
        }
    } catch {
        $lblStatus.Text = '오류: ' + $_.Exception.Message
    }
    $script:captureMode = ''
}

# ---------- 시작/정지 ----------
function Start-Run {
    if (-not $script:fitDone) {
        $ok = Fit-LectureWindow
        if (-not $ok) { return }
    }
    if ($null -eq $script:arrowX) {
        [void][System.Windows.Forms.MessageBox]::Show('먼저 ① 화살표 자리를 잡아 주세요. (화면에서 자동으로 찾기 또는 ① 버튼)', '강의 넘김 도우미', [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
        return
    }
    if ($null -eq $script:nextX) {
        [void][System.Windows.Forms.MessageBox]::Show('다음 강의 줄 자리가 아직 없습니다. ② 다음 강의를 누른 뒤 지금 보는 줄에 마우스를 두고, ② 를 한 번 더 눌러 그 아래 줄에 마우스를 두면 잡힙니다.', '강의 넘김 도우미', [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
        return
    }
    $script:running = $true
    $script:cool = 0
    $script:armed = $true
    $script:arrowDone = $false
    $script:afterArrow = $false
    $script:waitFill = $false
    $script:backTried = $false
    $script:page2 = $false
    $script:stall = 0
    $script:lastTop = -1
    $script:needToc = $false
    $script:greenStreak = 0
    $btnArrow.Enabled = $false
    $btnLeft.Enabled = $false
    $btnNext.Enabled = $false
    $btnToc.Enabled = $false
    $btnFit.Enabled = $false
    $btnAuto.Enabled = $false
    $btnStart.Enabled = $false
    $btnStop.Enabled = $true
    $lblStatus.Text = '화면을 훑기 시작합니다...'
    $timerTick.Start()
}

function Stop-Run {
    $script:running = $false
    $timerTick.Stop()
    $btnArrow.Enabled = $true
    $btnNext.Enabled = $true
    $btnToc.Enabled = $true
    $btnFit.Enabled = $true
    $btnAuto.Enabled = $true
    $btnLeft.Enabled = $true
    $btnStart.Enabled = $true
    $btnStop.Enabled = $false
    $lblStatus.Text = '멈췄습니다.'
}

# ---------- 1초마다 훑기 ----------
function Test-TocOpen {
    try {
        $b = Capture-Client
        $t = [AutoFinder]::FindToc($b)
        $b.Dispose()
        return $t.Open
    } catch { return $false }
}

function Write-Log([string]$msg) {
    try {
        $p = Join-Path $PSScriptRoot '강의넘김_로그.txt'
        $line = (Get-Date).ToString('MM-dd HH:mm:ss') + ' | ' + $msg
        [System.IO.File]::AppendAllText($p, $line + "`r`n", (New-Object System.Text.UTF8Encoding($false)))
    } catch { }
}

$timerTick = New-Object System.Windows.Forms.Timer
$timerTick.Interval = 2000
$timerTick.Add_Tick({
    if (-not $script:running) { return }
    if ($script:busy) { return }
    if ($script:cool -gt 0) {
        $script:cool = $script:cool - 1
        return
    }
    if ($script:needToc) {
        $script:needToc = $false
        if (($null -ne $script:tocX) -and (In-Client $script:tocX $script:tocY)) {
            [ClickHelper]::Click($script:tocX, $script:tocY)
            $script:cool = 3
            $lblStatus.Text = '목차 목록을 다시 엽니다...'
            return
        }
    }
    $script:busy = $true
    try {
        $bmp = New-Object System.Drawing.Bitmap($script:cliW, $script:cliH, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.CopyFromScreen($script:cliX, $script:cliY, 0, 0, $bmp.Size)
        $g.Dispose()
        $m = [BarScanner]::Measure($bmp)
        $bmp.Dispose()
    } catch {
        $lblStatus.Text = '훑기 오류: ' + $_.Exception.Message
        $script:busy = $false
        return
    }
    $script:busy = $false

    $topGreen = 0.0
    $topFill = 0.0
    $topFillR = 0.0
    $botFill = -1.0
    if ($m.topFound) {
        $topFill = $m.topFill
        $topGreen = $m.topGreen
        $topFillR = $m.topFillR
        if ($topFill -ge 0.97) {
            $lblTop.Text = ("맨 위 바: 다 참 (파랑 {0}% · 초록 {1}%) · y {2} ({3}~{4})" -f [int]($m.topBlue * 100), [int]($topGreen * 100), $m.topY, $m.topX0, $m.topX1)
        } else {
            $lblTop.Text = ("맨 위 바: {0}% 참 (왼쪽 {1}% · 초록 {2}%) · y {3} ({4}~{5})" -f [int]($topFill * 100), [int]($m.topFillL * 100), [int]($topGreen * 100), $m.topY, $m.topX0, $m.topX1)
        }
    } else {
        $lblTop.Text = '맨 위 바: 못 찾음'
    }
    if ($m.botFound) {
        $botFill = $m.botFill
        if ($botFill -gt 1) { $botFill = 1.0 }
        $lblBot.Text = ("아래 재생바: {0}% · y {1} ({2}~{3})" -f [int]($botFill * 100), $m.botY, $m.botX0, $m.botX1)
    } else {
        $lblBot.Text = '아래 재생바: 못 찾음'
    }

    Write-Log ("T cycle={0} p2={1} wf={2} found={3} y={4} x0={5} x1={6} fill={7:0.000} L={8:0.000} R={9:0.000} grn={10:0.000} blu={11:0.000} bot={12:0.000} gS={13} lS={14}" -f $script:cycle, [int]$script:page2, [int]$script:waitFill, [int]$m.topFound, $m.topY, $m.topX0, $m.topX1, $topFill, $m.topFillL, $m.topFillR, $topGreen, $m.topBlue, $botFill, $script:greenStreak, $script:leftStreak)
    # 0-1) 페이지를 넘긴 뒤(2쪽): 아래 재생바는 보지 않는다. 맨 위 바가 다 차면 다음 강의로.
    #      2쪽에서 막대가 안 차도 왼쪽 화살표(<)로 돌아가지 않고 그대로 기다린다.
    if ($script:page2) {
        # 막대 전체(왼쪽 33:03 + 오른쪽 36:09)가 100% 다 차야 이 강의가 끝난 것이다.
        if ($topFill -ge 0.99) { $script:greenStreak = $script:greenStreak + 1 } else { $script:greenStreak = 0 }
        if ($script:greenStreak -ge 2) {
            $script:page2 = $false
            $script:greenStreak = 0
            [void](Move-NextByScan)
            return
        }
        # 오른쪽 절반(퀴즈 몫)만 차 있고 왼쪽 절반이 덜 찼으면, 아직 영상이 남은 것이다.
        # 왼쪽 화살표(<)로 1쪽에 돌아가 이어서 채운다.
        if ($m.topFound -and ($m.topFillL -lt 0.99) -and ($topFillR -ge 0.99)) {
            $script:leftStreak = $script:leftStreak + 1
            if ($script:leftStreak -ge 2) {
                $script:leftStreak = 0
                if (($null -ne $script:leftX) -and (In-Client $script:leftX $script:leftY)) {
                    $script:page2 = $false
                    Do-Left
                    return
                }
            }
        } else { $script:leftStreak = 0 }
        $tp = [int]($topFill * 100)
        $lblStatus.Text = ("페이지 넘김 뒤 · 맨 위 {0}% (왼쪽 {1}% · 오른쪽 {2}%) · 다 차면 다음 강의로" -f $tp, [int]($m.topFillL * 100), [int]($topFillR * 100))
        return
    }

    # 0) 왼쪽 화살표로 돌아와 채우는 중: 맨 위 바가 다 차면 다시 오른쪽 화살표(>)를 누른다
    if ($script:waitFill) {
        $filled = ($m.topFound -and ($m.topFillL -ge 0.99)) -or ($topFill -ge 0.99)
        if ($filled) {
            if (($null -eq $script:arrowX) -or (-not (In-Client $script:arrowX $script:arrowY))) {
                $lblStatus.Text = '다 찼지만 오른쪽 화살표 자리가 안 맞습니다. ① 로 다시 잡아 주세요. (누르지 않음)'
                return
            }
            $script:waitFill = $false
            $script:greenStreak = 0
            Do-Arrow
            return
        }
        $bp = 0
        if ($botFill -ge 0) { $bp = [int]($botFill * 100) }
        $lblStatus.Text = ("< 로 돌아왔습니다. 다 찰 때까지 기다리는 중 · 맨 위 {0}% · 아래 {1}%" -f [int]($topFill * 100), $bp)
        return
    }

    # 1) 강의가 끝났다: 맨 위 바 전체가 다 찼다 (파란 부분이 25:07 지점까지) (2초 연속일 때만)
    $barDone = ($topFill -ge 0.99)
    if ($barDone) { $script:greenStreak = $script:greenStreak + 1 } else { $script:greenStreak = 0 }
    if ($script:greenStreak -ge 2) {
        [void](Move-NextByScan)
        return
    }

    # 1-1) 맨 위 바의 왼쪽 절반(동영상 몫)이 다 찼고 전체는 아직 안 찼으면
    #      퀴즈가 있는 2쪽으로 화살표를 눌러 넘긴다. (3초 연속일 때만)
    $leftDone = $m.topFound -and ($m.topFillL -ge 0.99) -and ($topFill -lt 0.99)
    if ($leftDone) { $script:leftStreak = $script:leftStreak + 1 } else { $script:leftStreak = 0 }
    if ($script:leftStreak -ge 2) {
        if (($null -ne $script:arrowX) -and (In-Client $script:arrowX $script:arrowY)) {
            $script:leftStreak = 0
            Do-Arrow
            return
        }
    }

    # 2) 아래 재생바는 판단에 쓰지 않는다.
    #    (재생바 픽셀 측정이 부정확해 영상이 남았는데 넘기는 사고가 있었다.
    #     영상이 끝났는지는 위쪽 진행 막대의 왼쪽(영상 몫)이 다 찼는지로만 본다.)

    $bfPct = 0
    if ($botFill -ge 0) { $bfPct = [int]($botFill * 100) }
    $lblStatus.Text = ("{0}번째 강의 · 맨 위 {1}% · 아래 {2}%" -f $script:cycle, [int]($topFill * 100), $bfPct)
})

$btnArrow.Add_Click({ Start-Capture 'arrow' })
$btnNext.Add_Click({ Start-Capture 'next' })
$btnToc.Add_Click({ Start-Capture 'toc' })
$btnLeft.Add_Click({ Start-Capture 'left' })
$btnAuto.Add_Click({ Find-AnchorsAuto })
$btnFit.Add_Click({
    if ($script:running) { return }
    $ok = Fit-LectureWindow
    if ($ok) { [void]$form.Focus() }
})
$btnStart.Add_Click({ Start-Run })
$btnStop.Add_Click({ Stop-Run })

$form.Add_FormClosing({
    $script:running = $false
    $timerTick.Stop()
})

$form.Add_Shown({
    $form.Activate()
    Load-State
    Update-AnchorLabel
    if ($null -ne $script:nextX) { $lblStatus.Text = '지난번에 잡아 둔 다음 강의 자리를 불러왔습니다. ④ 창 맞추기와 자동으로 찾기는 다시 하지 않아도 됩니다.' }
})

[void][System.Windows.Forms.Application]::Run($form)
