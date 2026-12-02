import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.white,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const FacebookIosHybridApp());
}

class FacebookIosHybridApp extends StatelessWidget {
  const FacebookIosHybridApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      debugShowCheckedModeBanner: false,
      title: 'Facebook',
      theme: CupertinoThemeData(
        brightness: Brightness.light,
        primaryColor: Color(0xFF1877F2),
        scaffoldBackgroundColor: Colors.white,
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
  double _loadingProgress = 0;

  final List<String> _tabUrls = [
    'https://m.facebook.com/',
    'https://m.facebook.com/friends/',
    'https://m.facebook.com/watch/',
    'https://m.facebook.com/notifications/',
    'https://m.facebook.com/bookmarks/',
  ];

  // Skrip CSS & JS yang sudah diperbaiki:
  // 1. Tidak merusak font ikon Facebook (menghilangkan kotak [X])
  // 2. Menghapus bilah tab atas web yang ganda
  // 3. Menghapus banner biru "Buka aplikasi" di bawah
  final String _iosCleanupScript = """
    (function() {
      if (!document.getElementById('ios-hybrid-style')) {
        var style = document.createElement('style');
        style.id = 'ios-hybrid-style';
        style.innerHTML = `
          body {
            background-color: #F2F2F7 !important;
            -webkit-tap-highlight-color: transparent;
          }
          /* Sembunyikan tab bar atas bawaan web agar tidak ganda dengan tab bar bawah iOS */
          div[role="tablist"],
          div[data-sigil="nav-bar"] {
            display: none !important;
          }
          /* Sembunyikan promo banner instal aplikasi */
          div[data-sigil="m-promo-banner"],
          #m_login_upsell,
          div[style*="position: fixed"][style*="bottom: 0"] {
            display: none !important;
          }
        `;
        document.head.appendChild(style);
      }

      // Hapus tombol/banner "Buka aplikasi" secara dinamis saat halaman digulir
      function removeAppBanners() {
        var elements = document.querySelectorAll('a, div, button, span');
        for (var i = 0; i < elements.length; i++) {
          var el = elements[i];
          if (el.innerText && el.innerText.trim() === 'Buka aplikasi') {
            var container = el.closest('div[style*="fixed"], div[data-sigil], div');
            if (container && container.offsetHeight < 120) {
              container.style.display = 'none';
            }
          }
        }
      }

      removeAppBanners();
      var observer = new MutationObserver(removeAppBanners);
      observer.observe(document.body, { childList: true, subtree: true });
    })();
  """;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFF2F2F7))
      ..setUserAgent(
        'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) '
        'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1',
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            setState(() {
              _loadingProgress = progress / 100.0;
            });
          },
          onPageFinished: (_) {
            _controller.runJavaScript(_iosCleanupScript);
          },
        ),
      )
      ..loadRequest(Uri.parse(_tabUrls[0]));
  }

  void _onTabTapped(int index) {
    if (_selectedIndex == index) {
      // Jika tab yang sama diketuk lagi, muat ulang halaman
      _controller.reload();
      return;
    }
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
        backgroundColor: Colors.white,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Garis indikator loading tipis khas iOS di bagian paling atas
              if (_loadingProgress < 1.0)
                LinearProgressIndicator(
                  value: _loadingProgress,
                  minHeight: 2,
                  backgroundColor: Colors.transparent,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF1877F2),
                  ),
                ),
              // Area utama Facebook tanpa header ganda
              Expanded(
                child: WebViewWidget(controller: _controller),
              ),
              // Bilah Navigasi Bawah Khas iPhone (CupertinoTabBar)
              CupertinoTabBar(
                currentIndex: _selectedIndex,
                onTap: _onTabTapped,
                activeColor: const Color(0xFF1877F2),
                inactiveColor: CupertinoColors.systemGrey,
                backgroundColor: CupertinoColors.systemBackground.withValues(alpha: 0.95),
                border: const Border(
                  top: BorderSide(
                    color: Color(0xFFD1D1D6),
                    width: 0.4,
                  ),
                ),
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
