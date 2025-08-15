import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class OnboardingScreen extends StatefulWidget {
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _pageIndex = 0;

  final List<Widget> _pages = [
    _OnboardingPage(text: 'Welcome to MorningPages.'),
    _OnboardingPage(text: 'A way to release all the clutter in your brain'),
    _OnboardingPage(text: '3 pages of handwritten text or 750 words'),
    _OnboardingPage(
      text: 'For more information, read the ',
      hyperlink: 'blog post',
      url: 'https://leighannchandler.com/blogs/news/are-morning-pages-worth-it-the-7-benefits-of-writing-every-morning',
    ),
  ];

  void _nextPage() {
    if (_pageIndex < _pages.length - 1) {
      _controller.nextPage(duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      Navigator.pushReplacementNamed(context, '/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6EEDC),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _pageIndex = i),
                itemBuilder: (context, i) => _pages[i],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(_pages.length, (i) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: 10, height: 10,
                      decoration: BoxDecoration(
                        color: i == _pageIndex ? Colors.brown[800] : Colors.brown[200],
                        shape: BoxShape.circle,
                      ),
                    )),
                  ),
                  ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFEAC56E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    ),
                    child: Text(
                      _pageIndex == _pages.length - 1 ? 'Get Started' : 'Next',
                      style: TextStyle(fontFamily: 'Inter', color: Colors.black),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final String text;
  final String? hyperlink;
  final String? url;
  const _OnboardingPage({required this.text, this.hyperlink, this.url});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (hyperlink != null && url != null)
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    fontFamily: 'PlayfairDisplay',
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: Colors.brown[800],
                    height: 1.3,
                  ),
                  children: [
                    TextSpan(text: text, style: TextStyle(fontFamily: 'PlayfairDisplay')),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: GestureDetector(
                        onTap: () async {
                          if (await canLaunchUrl(Uri.parse(url!))) {
                            await launchUrl(Uri.parse(url!), mode: LaunchMode.externalApplication);
                          }
                        },
                        child: Text(
                          hyperlink!,
                          style: TextStyle(
                            fontFamily: 'PlayfairDisplay',
                            color: Colors.blueAccent,
                            decoration: TextDecoration.underline,
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Text(
                text,
                style: TextStyle(
                  fontFamily: 'PlayfairDisplay',
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: Colors.brown[800],
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
} 