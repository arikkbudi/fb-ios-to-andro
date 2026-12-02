import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(const FacebookIosHybridApp());
}

class FacebookIosHybridApp extends StatelessWidget {
  const FacebookIosHybridApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      debugShowCheckedModeBanner: false,
      title: 'Facebook iOS',
      theme: CupertinoThemeData(
        brightness: Brightness.light,
        primaryColor: Color(0xFF007AFF), // Warna biru khas iOS
        scaffoldBackgroundColor: Color(0xFFF2F2F7),
      ),
      home: HybridHomeScreen(),
    );
  }
}

class HybridHomeScreen extends StatefulWidget {
  const HybridHomeScreen({super.key});

  @override
  State<HybridHomeScreen> createState() => _HybridHomeScreenState();
}

class _HybridHomeScreenState extends State<HybridHomeScreen> {
  late final WebViewController _controller;
  int _selectedIndex = 0;
  bool _isLoading = true;

  // Daftar URL untuk masing-masing tab di Bottom Bar iOS
  final List<String> _tabUrls = [
    'https://m.facebook.com/',
    'https://m.facebook.com/friends/',
    'https://m.facebook.com/watch/',
    'https://m.facebook.com/notifications/',
    'https://m.facebook.com/bookmarks/',
  ];

  // CSS khusus untuk menyembunyikan header tab web bawaan dan membulatkan kartu ala iOS
  final String _iosCustomCss = """
    (function() {
      var style = document.createElement('style');
      style.innerHTML = `
        * {
          font-family: -apple-system, BlinkMacSystemFont, "SF Pro Text", "Helvetica Neue", sans-serif !important;
        }
        /* Menyembunyikan bilah navigasi atas web agar digantikan tab bar iOS */
        div[role="tablist"] {
          display: none !important;
        }
        /* Membuat sudut kartu postingan lebih membulat khas iOS */
        article, div[data-tracking-duration-id] {
          border-radius: 14px !important;
          margin: 8px 10px !important;
          overflow: hidden !important;
        }
      `;
      document.head.appendChild(style);
    })();
  """;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      // Menyamar sebagai Safari di iPhone agar Facebook memuat layout versi iOS
      ..setUserAgent(
        'Mozilla/5.0 (iPhone; CPU iPhone OS 17_5 like Mac OS X) '
        'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Mobile/15E148 Safari/604.1',
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            setState(() => _isLoading = true);
          },
          onPageFinished: (_) {
            // Suntikkan CSS iOS setiap kali halaman selesai dimuat
            _controller.runJavaScript(_iosCustomCss);
            setState(() => _isLoading = false);
          },
        ),
      )
      ..loadRequest(Uri.parse(_tabUrls[0]));
  }

  void _onTabTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _controller.loadRequest(Uri.parse(_tabUrls[index]));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (await _controller.canGoBack()) {
          await _controller.goBack();
        }
      },
      child: CupertinoPageScaffold(
        navigationBar: CupertinoNavigationBar(
          middle: const Text(
            'facebook',
            style: TextStyle(
              color: Color(0xFF1877F2),
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          trailing: _isLoading
              ? const CupertinoActivityIndicator(radius: 9)
              : GestureDetector(
                  onTap: () => _controller.reload(),
                  child: const Icon(CupertinoIcons.refresh, size: 20),
                ),
          backgroundColor: CupertinoColors.systemBackground.withValues(alpha: 0.9),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Area WebView Facebook
              Expanded(
                child: WebViewWidget(controller: _controller),
              ),
              // Bilah Navigasi Bawah Khas iPhone (CupertinoTabBar)
              CupertinoTabBar(
                currentIndex: _selectedIndex,
                onTap: _onTabTapped,
                activeColor: const Color(0xFF1877F2),
                inactiveColor: CupertinoColors.systemGrey,
                backgroundColor: CupertinoColors.systemBackground.withValues(alpha: 0.92),
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(CupertinoIcons.house),
                    activeIcon: Icon(CupertinoIcons.house_fill),
                    label: 'Beranda',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(CupertinoIcons.person_2),
                    activeIcon: Icon(CupertinoIcons.person_2_fill),
                    label: 'Teman',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(CupertinoIcons.play_rectangle),
                    activeIcon: Icon(CupertinoIcons.play_rectangle_fill),
                    label: 'Video',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(CupertinoIcons.bell),
                    activeIcon: Icon(CupertinoIcons.bell_fill),
                    label: 'Notifikasi',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(CupertinoIcons.bars),
                    label: 'Menu',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
