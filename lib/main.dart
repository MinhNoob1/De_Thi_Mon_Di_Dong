import 'package:de_thi/providers/auth_provider.dart';
import 'package:de_thi/providers/cart_provider.dart'; 
import 'package:de_thi/providers/order_provider.dart';
import 'package:de_thi/providers/product_provider.dart';
import 'package:de_thi/providers/wishlist_provider.dart'; 
import 'package:de_thi/screens/auth/login_screen.dart';
import 'package:de_thi/screens/cart/cart_screen.dart';
import 'package:de_thi/screens/profile/profile_screen.dart';
import 'package:de_thi/screens/wishlist/wishlist_screen.dart'; 
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home/home_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:de_thi/screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (ctx) => AuthProvider()),
        ChangeNotifierProvider(create: (ctx) => CartProvider()),
        ChangeNotifierProvider(create: (ctx) => OrderProvider()..fetchAndSetOrders()),
        ChangeNotifierProvider(create: (ctx) => ProductProvider()),
        ChangeNotifierProvider(create: (ctx) => WishlistProvider()..fetchAndSetWishlist()),
      ],
      child: MaterialApp(
        title: 'My Shop',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.deepOrange,
          scaffoldBackgroundColor: const Color(0xFFF5F6F9),
          fontFamily: GoogleFonts.poppins().fontFamily,
          
          // --- CẬP NHẬT THEME APPBAR TẠI ĐÂY ---
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.deepOrange, // Nền màu Cam
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.white), // Icon màu Trắng
            titleTextStyle: TextStyle(
              color: Colors.white, // Chữ màu Trắng
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          // -------------------------------------

          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            ),
          ),
        ),
        home: Consumer<AuthProvider>(
          builder: (ctx, auth, _) => auth.isAuth
              ? const MainScaffold()
              : FutureBuilder(
                  future: auth.tryAutoLogin(),
                  builder: (ctx, authResultSnapshot) {
                    if (authResultSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const SplashScreen();
                    }
                    return const LoginScreen();
                  },
                ),
        ),
      ),
    );
  }
}

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),       // 0: Trang chủ
    const CartScreen(),       // 1: Giỏ hàng
    const WishlistScreen(),   // 2: Yêu thích
    const ProfileScreen(),    // 3: Tài khoản
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.deepOrange,
        unselectedItemColor: Colors.grey,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home), 
            label: 'Trang chủ'
          ),
          BottomNavigationBarItem(
            icon: Consumer<CartProvider>(
              builder: (ctx, cart, child) => Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.shopping_cart),
                  if (cart.itemCount > 0)
                    Positioned(
                      right: -5,
                      top: -5,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white, width: 1),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '${cart.itemCount}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    )
                ],
              ),
            ),
            label: 'Giỏ hàng',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.favorite), 
            label: 'Yêu thích'
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person), 
            label: 'Tôi'
          ),
        ],
      ),
    );
  }
}