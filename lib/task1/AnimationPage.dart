import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SlideData {
  final String firstTitle;
  final String midTitle;
  final String secondTitle;
  final Color color;
  final Color updateColor;
  SlideData(
    this.firstTitle,
    this.midTitle,
    this.secondTitle,
    this.color,
    this.updateColor,
  );
}

class SlideshowScreen extends StatefulWidget {
  const SlideshowScreen({super.key});

  @override
  State<SlideshowScreen> createState() => _SlideshowScreenState();
}

class _SlideshowScreenState extends State<SlideshowScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  Timer? _timer;
  double _pageOpacity = 1.0;
  bool _isLoopingBack = false;
  bool _isUserNavigating = false;

  final List<SlideData> slides = [
    SlideData(
      "How much\nof my earnings\ndo I get to keep?",
      "100%.",
      "We charge zero\ncommission on\nyour sales.",
      Color(0XFF27AE60),
      Color(0XFF053F1D),
    ),
    SlideData(
      "Will I get paid\non time,\nand is it safe?",
      "Always",
      "Payment are\nsecure and\non-time,\neverytime.",
      Color(0XFF2980B9),
      Color(0XFF05283F),
    ),
    SlideData(
      "Can I reach more\ncustomers beyond\nmy area?",
      "Yes!",
      "We deliver to\n20,000+ pin codes\nacross India.",
      Color(0XFF9B59B6),
      Color(0XFF280337),
    ),
    SlideData(
      "What if most of my\nsales happen offline?",
      "No worries",
      "offline exposure is\npart of the plan.",
      Color(0XFFE67E22),
      Color(0XFF47260A),
    ),
    SlideData(
      "How do I minimize\nreturns and losses?",
      "With us,",
      "you get fewer\nreturns and more profit.",
      Color(0XFFE74C3C),
      Color(0XFF4B0C05),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _startAutoSlideTimer();
  }

  void _startAutoSlideTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 3300), (Timer timer) {
      if (!_pageController.hasClients || _isLoopingBack || _isUserNavigating) {
        return;
      }

      final currentPage = _pageController.page?.round() ?? 0;

      if (currentPage >= slides.length - 1) {
        _isLoopingBack = true;

        setState(() {
          _pageOpacity = 0.9;
        });

        Future.delayed(const Duration(milliseconds: 500)).then((_) {
          if (!_pageController.hasClients || !mounted) {
            _isLoopingBack = false;
            return;
          }

          _pageController.jumpToPage(0);

          setState(() {
            _pageOpacity = 1.0;
          });

          _isLoopingBack = false;
        });
        return;
      }

      _pageController.nextPage(
        duration: const Duration(milliseconds: 333),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          AnimatedOpacity(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOut,
            opacity: _pageOpacity,
            child: PageView.builder(
              scrollDirection: Axis.vertical,
              controller: _pageController,
              itemCount: slides.length,
              itemBuilder: (context, index) {
                final slide = slides[index];
                return Container(
                  padding: const EdgeInsets.only(left: 10),
                  alignment: Alignment.centerLeft,
                  color: slide.color,
                  child: SlidePageItem(slide: slide, index: index),
                );
              },
            ),
          ),
          Positioned(
            top: 40,
            right: 16,
            child: InkWell(
              onTap: () {
                _isUserNavigating = true;
                _timer?.cancel();
                if (!_pageController.hasClients) return;
                final currentPage = _pageController.page?.round() ?? 0;
                if (currentPage >= slides.length - 1) {
                  _pageController.jumpToPage(0);
                  setState(() {
                    _pageOpacity = 1.0;
                  });
                } else {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 333),
                    curve: Curves.easeOutCubic,
                  );
                }
                _isUserNavigating = false;
                _startAutoSlideTimer();
              },
              child: Container(
                height: 34,
                width: 69,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(50)
                ),
                child: Center(
                  child: const Text(
                    'SKIP',
                    style: TextStyle(
                      fontFamily: 'Lexend',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SlidePageItem extends StatefulWidget {
  final SlideData slide;
  final int index;
  const SlidePageItem({super.key, required this.slide, required this.index});

  @override
  State<SlidePageItem> createState() => _SlidePageItemState();
}

class _SlidePageItemState extends State<SlidePageItem> {
  bool _isLoaded = false;
  bool _entered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.index == 0) {
        Future.delayed(const Duration(milliseconds: 100)).then((_) {
          if (!mounted) return;
          setState(() => _entered = true);
        });

        Future.delayed(const Duration(milliseconds: 1500)).then((_) {
          if (!mounted) return;
          setState(() => _isLoaded = true);
        });
      } else {
        Future.delayed(const Duration(milliseconds: 1500)).then((_) {
          if (!mounted) return;
          setState(() => _isLoaded = true);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(25),
      alignment: Alignment.centerLeft,
      color: widget.slide.color,
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        alignment: _isLoaded
            ? const Alignment(-1, -0.2)
            : const Alignment(-1, 0.31),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.index == 0)
              AnimatedSlide(
                offset: _entered ? Offset.zero : const Offset(0, 20),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutSine,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 600),
                  opacity: _entered ? 1.0 : 0.0,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    style: TextStyle(
                      fontFamily: 'Lexend',
                      fontSize: _isLoaded ? 26 : 30,
                      color: _isLoaded
                          ? widget.slide.updateColor
                          : Colors.white,
                      fontWeight: FontWeight.w600,
                      height: _isLoaded ? 1.0 : 1.2,
                    ),
                    child: Text(
                      widget.slide.firstTitle,
                      textAlign: TextAlign.left,
                    ),
                  ),
                ),
              )
            else
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                style: TextStyle(
                  fontFamily: 'Lexend',
                  fontSize: _isLoaded ? 26 : 30,
                  color: _isLoaded ? widget.slide.updateColor : Colors.white,
                  fontWeight: FontWeight.w600,
                  height: _isLoaded ? 1.0 : 1.2,
                ),
                child: Text(widget.slide.firstTitle, textAlign: TextAlign.left),
              ),

            const SizedBox(height: 20),

            AnimatedSlide(
              offset: _isLoaded ? Offset.zero : const Offset(20, 2),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutSine,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 400),
                opacity: _isLoaded ? 1.0 : 0.0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.slide.midTitle,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontFamily: 'Lexend',
                        color: Colors.white,
                        fontSize: 50,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    Text(
                      widget.slide.secondTitle,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontFamily: 'Lexend',
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
