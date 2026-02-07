import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:geo_recorder/controller/gallery/gallery_controller.dart';
import 'package:geo_recorder/pages/account/account_page.dart';
import 'package:geo_recorder/pages/camera/camera_page.dart';
import 'package:geo_recorder/pages/gallery/gallery.dart';
import 'package:get/get.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;
  late PersistentTabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PersistentTabController(initialIndex: 0);
  }

      List<PersistentBottomNavBarItem> _navBarsItems() {
        return [
            PersistentBottomNavBarItem(
                icon: const Icon(CupertinoIcons.photo_on_rectangle),
                title: ("Gallery"),
                activeColorPrimary: CupertinoColors.activeBlue,
                inactiveColorPrimary: CupertinoColors.systemGrey,
                
            ),
            PersistentBottomNavBarItem(
                icon: const Icon(CupertinoIcons.camera,
                ),
                title: ("Camera"),
                activeColorPrimary: CupertinoColors.activeBlue,
                inactiveColorPrimary: CupertinoColors.systemGrey,
            ),
            PersistentBottomNavBarItem(
                icon: const Icon(CupertinoIcons.person,),
                title: ("Account"),
                activeColorPrimary: CupertinoColors.activeBlue,
                inactiveColorPrimary: CupertinoColors.systemGrey,
            ),
        ];
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PersistentTabView(
        context,
        controller: _controller,
        screens:  const [
          GalleryPage(key: PageStorageKey("gallery")),
          CameraPage(),
          AccountPage(),
        ],
        items: _navBarsItems(),
        handleAndroidBackButtonPress: true, 
        resizeToAvoidBottomInset: true,
        onItemSelected: (index) {
          if (index == 0) { 
            Get.find<GalleryController>().loadVideos();
          }
  },
        stateManagement: true,
        hideNavigationBarWhenKeyboardAppears: true,
        popBehaviorOnSelectedNavBarItemPress: PopBehavior.all,
        padding: const EdgeInsets.only(top: 8),
        backgroundColor: Colors.grey.shade100,
        isVisible: true,
        animationSettings: const NavBarAnimationSettings(
            navBarItemAnimation: ItemAnimationSettings( 
                duration: Duration(milliseconds: 400),
                curve: Curves.ease,
            ),
            screenTransitionAnimation: ScreenTransitionAnimationSettings(
                animateTabTransition: true,
                duration: Duration(milliseconds: 200),
                screenTransitionAnimationType: ScreenTransitionAnimationType.fadeIn,
            ),
        ),
        confineToSafeArea: true,
        navBarHeight: kBottomNavigationBarHeight,
        navBarStyle: NavBarStyle.style9, 
      )
    );
  }
}
