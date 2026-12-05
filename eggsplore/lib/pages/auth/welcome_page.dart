import 'package:eggsplore/app_routes.dart';
import 'package:eggsplore/widget/auth_extras.dart';
import 'package:eggsplore/widget/bottomAuth.dart';
import 'package:eggsplore/bar/buttom_banner.dart';
import 'package:eggsplore/constants/text_string.dart';
import 'package:flutter/material.dart';
import '../../constants/images.dart';
import '../../constants/sizes.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen ({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = Appsized(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            top: 0,
            bottom: spacing.lg
          ),
          child: Column(
            children: [
              //Image Big Logo
              Image(
                image: AssetImage(AppImages.introLogo),
                width: double.infinity,
                height: MediaQuery.of(context).size.height / 2,
                fit: BoxFit.fitWidth,
              ),
    
              SizedBox(height: spacing.xl),
              RichText(
                textAlign: TextAlign.center,
                text:TextSpan(
                  style: const TextStyle(
                    fontSize: Appsized.fontxl,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  children: [
                    TextSpan(
                      text: AppStrings.introTitle_1
                    ),
                    TextSpan(
                      text: AppStrings.introTitle_2,
                      style: const TextStyle(
                        color: Colors.orange,
                      )
                    )
                  ]
                )
              ),

              SizedBox(height: spacing.md),
              //sub
              SizedBox(
                width: 300,
                child: Text(
                  AppStrings.introSub,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: Appsized.fontSm,
                    color: Colors.black54,
                  ),
                ),
              ),

              SizedBox(height: spacing.xl),

              //login button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 36),
                child: Column(
                  children: [
                    BottomAuth(
                      text: AppStrings.login,
                      onPressed: () {
                        Navigator.pushNamed(context, AppRoutes.login);
                      },
                    ),
                    const SizedBox(height: 14),
                    //register button
                    BottomAuth(
                      text: AppStrings.register,
                      backgroundColor: Colors.white,
                      textColor: Colors.black,
                      onPressed: () {
                        Navigator.pushNamed(context, AppRoutes.register);
                      },
                    ),
                    const SizedBox(height: 18),
                    const AuthPerks(compact: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
         bottomNavigationBar: const BottomBanner(),
    );
  }
}

