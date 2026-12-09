import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

import 'package:khedma/core/theme/app_colors.dart';
import 'package:khedma/core/models/user_model.dart';
import 'package:khedma/core/routes/app_routes.dart';

import 'package:khedma/features/worker_registration/presentation/cubit/worker_registration_cubit.dart';
import 'package:khedma/features/worker_registration/presentation/cubit/worker_registration_state.dart';

class WorkerRegistrationScreen extends StatefulWidget {
  final UserModel user;

  const WorkerRegistrationScreen({super.key, required this.user});

  @override
  State<WorkerRegistrationScreen> createState() =>
      _WorkerRegistrationScreenState();
}

class _WorkerRegistrationScreenState extends State<WorkerRegistrationScreen> {
  final specialtyController = TextEditingController();
  final experienceController = TextEditingController();
  final bioController = TextEditingController();
  final areaController = TextEditingController();
  final phoneController = TextEditingController();

  String? selectedProfession;

  File? profileImage;

  final ImagePicker picker = ImagePicker();

  @override
  void dispose() {
    specialtyController.dispose();
    experienceController.dispose();
    bioController.dispose();
    areaController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  // Pick Profile Image
  Future<void> pickImage() async {
    final XFile? pickedImage = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (pickedImage != null) {
      setState(() {
        profileImage = File(pickedImage.path);
      });
    }
  }

  // Validate Form
  bool validateForm() {
    if (selectedProfession == null) {
      showMessage('Please select your profession');
      return false;
    }

    if (specialtyController.text.trim().isEmpty) {
      showMessage('Please enter your specialty');
      return false;
    }

    final experience = int.tryParse(experienceController.text.trim());

    if (experience == null || experience < 0) {
      showMessage('Please enter a valid experience');
      return false;
    }

    if (bioController.text.trim().isEmpty) {
      showMessage('Please enter your bio');
      return false;
    }

    if (areaController.text.trim().isEmpty) {
      showMessage('Please enter your location');
      return false;
    }

    final phone = phoneController.text.trim();

    if (!RegExp(r'^\+\d{8,15}$').hasMatch(phone)) {
      showMessage('Please enter a valid phone number');
      return false;
    }

    return true;
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  // Submit Worker Registration
  Future<void> submitWorker(BuildContext context) async {
    if (!validateForm()) return;

    String avatar = '';

    if (profileImage != null) {
      final bytes = await profileImage!.readAsBytes();

      final extension = profileImage!.path.split('.').last.toLowerCase();

      final mimeType = extension == 'png' ? 'image/png' : 'image/jpeg';

      avatar = 'data:$mimeType;base64,${base64Encode(bytes)}';
    }

    if (!context.mounted) return;

    final workerData = {
      'userId': widget.user.id,
      'name': widget.user.name,
      'job': selectedProfession,
      'specialty': specialtyController.text.trim(),
      'experience': int.parse(experienceController.text.trim()),
      'area': areaController.text.trim(),
      'phone': phoneController.text.trim(),
      'bio': bioController.text.trim(),
      'rating': 0.0,
      'status': 'pending',
      'avatar': avatar,
      'available': false,
      'portfolioImages': [],
      'reviews': [],
    };

    context.read<WorkerRegistrationCubit>().registerWorker(
      workerData: workerData,
    );
  }

  // Reusable Text Field
  Widget buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    Widget? prefixIcon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            prefixIcon: prefixIcon,
            filled: true,
            fillColor: AppColors.cardBackground,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.primaryColor),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => WorkerRegistrationCubit(),
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          leading: IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Icons.arrow_back),
          ),
          title: Text(
            'Join as a Worker',
            style: TextStyle(color: AppColors.textPrimary),
          ),
        ),

        body: BlocConsumer<WorkerRegistrationCubit, WorkerRegistrationState>(
          listener: (context, state) {
            if (state is WorkerRegistrationSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Your request has been submitted successfully'),
                ),
              );

              Navigator.pushReplacementNamed(
                context,
                AppRoutes.workerDashboard,
              );
            }

            if (state is WorkerRegistrationError) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.message)));
            }
          },

          builder: (context, state) {
            return SafeArea(
              child: SingleChildScrollView(
                child: Center(
                  child: Column(
                    children: [
                      const SizedBox(height: 10),

                      Text(
                        "Fill in your details and we'll review your request",
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Profile Image
                      GestureDetector(
                        onTap: pickImage,
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 55,
                              backgroundColor: AppColors.primaryLight,
                              backgroundImage: profileImage != null
                                  ? FileImage(profileImage!)
                                  : null,
                              child: profileImage == null
                                  ? Image.asset(
                                      'assets/icons/user-round.png',
                                      width: 38,
                                      height: 38,
                                      color: AppColors.primaryColor,
                                    )
                                  : null,
                            ),

                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: CircleAvatar(
                                radius: 18,
                                backgroundColor: AppColors.primaryColor,
                                child: Image.asset(
                                  'assets/icons/camera.png',
                                  width: 15,
                                  height: 15,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Profession
                            Text(
                              'Profession',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 8),

                            DropdownButtonFormField<String>(
                              initialValue: selectedProfession,
                              hint: Text(
                                'Select your profession',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: AppColors.cardBackground,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: AppColors.primaryColor,
                                  ),
                                ),
                              ),

                              items:
                                  [
                                    'Plumber',
                                    'Electrician',
                                    'Carpenter',
                                    'AC Technician',
                                    'Appliance Repair Technician',
                                    'Painter',
                                    'Cleaner',
                                    'Home Maintenance',
                                    'Gardener',
                                    'Pest Control',
                                    'Other',
                                  ].map((profession) {
                                    return DropdownMenuItem(
                                      value: profession,
                                      child: Text(profession),
                                    );
                                  }).toList(),

                              onChanged: (value) {
                                setState(() {
                                  selectedProfession = value;
                                });
                              },
                            ),

                            const SizedBox(height: 16),

                            // Specialty
                            buildTextField(
                              label: 'Specialty',
                              hint: 'Enter your specialty',
                              controller: specialtyController,
                            ),

                            const SizedBox(height: 16),

                            // Experience
                            buildTextField(
                              label: 'Years of Experience',
                              hint: 'Enter years of experience',
                              controller: experienceController,
                              keyboardType: TextInputType.number,
                            ),

                            const SizedBox(height: 16),

                            // Bio
                            buildTextField(
                              label: 'Bio',
                              hint: 'Tell us about your work',
                              controller: bioController,
                              maxLines: 4,
                            ),

                            const SizedBox(height: 16),

                            // Location
                            buildTextField(
                              label: 'Location',
                              hint: 'Enter your area',
                              controller: areaController,
                            ),

                            const SizedBox(height: 16),

                            // Phone Number Label
                            Text(
                              'Phone Number',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 8),

                            // Phone Number
                            IntlPhoneField(
                              initialCountryCode: 'EG',
                              disableLengthCheck: false,
                              controller: phoneController,
                              decoration: InputDecoration(
                                hintText: 'Enter your phone number',
                                hintStyle: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                                filled: true,
                                fillColor: AppColors.cardBackground,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: AppColors.primaryColor,
                                  ),
                                ),
                              ),

                              onChanged: (phone) {
                                phoneController.text = phone.completeNumber;
                              },
                            ),

                            const SizedBox(height: 14),

                            // Submit Button
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed:
                                    state is WorkerRegistrationLoading ||
                                        state is WorkerRegistrationSuccess
                                    ? null
                                    : () => submitWorker(context),

                                child: state is WorkerRegistrationLoading
                                    ? const CircularProgressIndicator(
                                        color: Colors.white,
                                      )
                                    : Text(
                                        state is WorkerRegistrationSuccess
                                            ? 'Request Submitted'
                                            : 'Submit Request',
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
