import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

// Bottom navigation index provider
class NavIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) => state = index;
}

final navIndexProvider = NotifierProvider<NavIndexNotifier, int>(NavIndexNotifier.new);

// WebView loading progress provider
class WebViewProgress extends Notifier<int> {
  @override
  int build() => 0;

  void setProgress(int progress) {
    state = progress;
  }
}

final webViewProgressProvider = NotifierProvider<WebViewProgress, int>(WebViewProgress.new);

// WebViewController provider
final webViewControllerProvider = Provider<WebViewController>((ref) {
  final controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setNavigationDelegate(
      NavigationDelegate(
        onProgress: (int progress) {
          ref.read(webViewProgressProvider.notifier).setProgress(progress);
        },

        onPageStarted: (String url) {
          debugPrint("Started: $url");
        },
        onPageFinished: (String url) {
          debugPrint("Finished: $url");
          ref.read(webViewProgressProvider.notifier).setProgress(100);
        },
        // onWebResourceError: (WebResourceError error) {
        //   debugPrint(
        //     "Error: ${error.errorCode} - ${error.description}",
        //   );
        // },
        onNavigationRequest: (NavigationRequest request) {
          debugPrint("Navigation: ${request.url}");
          return NavigationDecision.navigate;
        },
      ),
    )
    ..loadRequest(Uri.parse('https://alpha.bealls.com/login/'));
  return controller;
});

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter WebView Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(navIndexProvider);
    final progress = ref.watch(webViewProgressProvider);

    final List<Widget> screens = [
      const WebViewContent(),
      const RewardsScreen(),
      const ProfileScreen(),
    ];

    final List<String> titles = [
      'Shop',
      'Rewards',
      'Profile',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[selectedIndex]),
        bottom: (selectedIndex == 0 && progress < 100)
            ? PreferredSize(
                preferredSize: const Size.fromHeight(4.0),
                child: LinearProgressIndicator(
                  value: progress / 100.0,
                ),
              )
            : null,
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) => ref.read(navIndexProvider.notifier).setIndex(index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Shop',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star),
            label: 'Rewards',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class WebViewContent extends ConsumerWidget {
  const WebViewContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // final controller = ref.watch(webViewControllerProvider);
    // return WebViewWidget(controller: controller);



    return InAppWebView(
      initialSettings: InAppWebViewSettings(
        isInspectable: true,
      ),
      initialUrlRequest: URLRequest(
        url: WebUri("https://alpha.bealls.com/login/"),
      ),

      onWebViewCreated: (controller) {
        // Save controller if needed
      },
      shouldOverrideUrlLoading: (controller, navigationAction) async {
        debugPrint("URL: ${navigationAction.request.url}");
        return NavigationActionPolicy.ALLOW;
      },
      // shouldOverrideUrlLoading: (controller, navigationAction) async {
      //   final url = navigationAction.request.url?.toString();
      //
      //   if (url == "about:blank") {
      //     Navigator.pop(context);
      //     return NavigationActionPolicy.CANCEL;
      //   }
      //
      //   return NavigationActionPolicy.ALLOW;
      // },

      // onCreateWindow: (controller, createWindowAction) async {
      //   final request = createWindowAction.request;
      //   await controller.loadUrl(urlRequest: request);
      //   return true;
      // },


      // Working but testing X
      // onCreateWindow: (controller, createWindowAction) async {
      //   Navigator.push(
      //     context,
      //     MaterialPageRoute(
      //       builder: (_) => SezzlePopupPage(
      //         windowId: createWindowAction.windowId,
      //       ),
      //     ),
      //   );
      //
      //   return true;
      // },

      onCreateWindow: (controller, createWindowAction) async {
        final windowId = createWindowAction.windowId;

        if (windowId == null) {
          return false;
        }

        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => SezzlePopupPage(
              windowId: windowId,
            ),
          ),
        );

        return true;
      },

      // onLoadStart: (controller, url) {
      //   if (url?.toString() == "about:blank") {
      //     Navigator.pop(context);
      //   }
      // },
      onLoadStart: (controller, url) {
        debugPrint("Popup URL: $url");
      },

    );
  }
}

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.star, size: 80, color: Colors.deepPurple),
          SizedBox(height: 16),
          Text('Your Rewards', style: TextStyle(fontSize: 24)),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person, size: 80, color: Colors.deepPurple),
          SizedBox(height: 16),
          Text('User Profile', style: TextStyle(fontSize: 24)),
        ],
      ),
    );
  }
}


// class SezzlePopupPage extends StatelessWidget {
//   final int windowId;
//
//   const SezzlePopupPage({
//     super.key,
//     required this.windowId,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Sezzle"),
//       ),
//       body: InAppWebView(
//
//         // ⭐⭐⭐ THIS IS THE IMPORTANT PART
//         windowId: windowId,
//
//         onCloseWindow: (controller) {
//           Navigator.pop(context);
//         },
//       ),
//     );
//   }
// }

class SezzlePopupPage extends StatelessWidget {
  final int windowId;

  const SezzlePopupPage({
    super.key,
    required this.windowId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sezzle'),
      ),
      body: InAppWebView(
        windowId: windowId,

        onCloseWindow: (controller) {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        },

        onWebViewCreated: (controller) {
          debugPrint('Sezzle popup WebView created');
        },

        onLoadStart: (controller, url) {
          debugPrint('Sezzle popup load start: $url');

          // Some Sezzle flows can navigate to about:blank
          // when the checkout is cancelled.
          if (url?.toString() == 'about:blank') {
            Navigator.of(context).pop();
          }
        },

        onConsoleMessage: (controller, consoleMessage) {
          debugPrint(
            'Sezzle: ${consoleMessage.message}',
          );
        },
      ),
    );
  }
}