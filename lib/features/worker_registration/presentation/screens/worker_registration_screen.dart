import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

import 'package:khedma/core/models/user_model.dart';
import 'package:khedma/core/theme/app_colors.dart';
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
  final nameController = TextEditingController();
  final specialtyController = TextEditingController();
  final experienceController = TextEditingController();
  final bioController = TextEditingController();
  final areaController = TextEditingController();

  String? selectedProfession;

  String completePhoneNumber = '';

  File? profileImage;

  final ImagePicker picker = ImagePicker();

  final List<String> professions = [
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
  ];

  @override
  void initState() {
    super.initState();
    nameController.text = widget.user.name;
  }

  @override
  void dispose() {
    nameController.dispose();
    specialtyController.dispose();
    experienceController.dispose();
    bioController.dispose();
    areaController.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    final XFile? pickedImage = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedImage != null) {
      setState(() {
        profileImage = File(pickedImage.path);
      });
    }
  }

  String? validateInputs() {
    if (selectedProfession == null) {
      return 'Please select your profession';
    }

    if (specialtyController.text.trim().isEmpty) {
      return 'Please enter your specialty';
    }

    final experience = int.tryParse(experienceController.text.trim());

    if (experience == null || experience < 0) {
      return 'Please enter a valid experience';
    }

    if (bioController.text.trim().isEmpty) {
      return 'Please enter your bio';
    }

    if (areaController.text.trim().isEmpty) {
      return 'Please enter your area';
    }

    if (completePhoneNumber.isEmpty ||
        !RegExp(r'^\+\d{8,15}$').hasMatch(completePhoneNumber)) {
      return 'Please enter a valid phone number';
    }

    return null;
  }

  Future<void> submitWorker(BuildContext context) async {
    final errorMessage = validateInputs();

    if (errorMessage != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage)));
      return;
    }

    String avatar = '';

    if (profileImage != null) {
      final bytes = await profileImage!.readAsBytes();

      avatar = 'data:image/jpeg;base64,${base64Encode(bytes)}';
    }

    final workerData = {
      'userId': widget.user.id,
      'name': nameController.text.trim(),
      'job': selectedProfession,
      'specialty': specialtyController.text.trim(),
      'experience': int.parse(experienceController.text.trim()),
      'area': areaController.text.trim(),
      'phone': completePhoneNumber,
      'bio': bioController.text.trim(),
      'rating': 0.0,
      'status': 'pending',
      'avatar': avatar,
      'available': false,
      'portfolioImages': [],
      'reviews': [],
    };

    if (!mounted) return;

    context.read<WorkerRegistrationCubit>().registerWorker(
      workerData: workerData,
    );
  }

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
        backgroundColor: AppColors.backgroundColor,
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
                  content: Text(
                    'Your registration has been submitted successfully',
                  ),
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
            final isLoading = state is WorkerRegistrationLoading;

            return SafeArea(
              child: SingleChildScrollView(
                child: Center(
                  child: Column(
                    children: [
                      const SizedBox(height: 16),

                      Text(
                        "Fill in your details and we'll review your request",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(height: 20),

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
                                  ? Icon(
                                      Icons.person,
                                      size: 45,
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
                                child: const Icon(
                                  Icons.camera_alt,
                                  size: 17,
                                  color: Colors.white,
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
                          children: [
                            buildTextField(
                              label: 'Full Name',
                              hint: 'Enter your full name',
                              controller: nameController,
                              prefixIcon: const Icon(Icons.person_outline),
                            ),

                            const SizedBox(height: 16),

                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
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
                                  items: professions.map((profession) {
                                    return DropdownMenuItem<String>(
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
                              ],
                            ),

                            const SizedBox(height: 16),

                            buildTextField(
                              label: 'Specialty',
                              hint: 'Enter your specialty',
                              controller: specialtyController,
                              prefixIcon: const Icon(Icons.work_outline),
                            ),

                            const SizedBox(height: 16),

                            buildTextField(
                              label: 'Years of Experience',
                              hint: 'Enter years of experience',
                              controller: experienceController,
                              keyboardType: TextInputType.number,
                              prefixIcon: const Icon(Icons.timeline),
                            ),

                            const SizedBox(height: 16),

                            buildTextField(
                              label: 'Bio',
                              hint: 'Tell us about yourself',
                              controller: bioController,
                              maxLines: 3,
                              prefixIcon: const Icon(
                                Icons.description_outlined,
                              ),
                            ),

                            const SizedBox(height: 16),

                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Phone Number',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),

                                IntlPhoneField(
                                  initialCountryCode: 'EG',
                                  disableLengthCheck: false,
                                  keyboardType: TextInputType.phone,
                                  decoration: InputDecoration(
                                    hintText: 'Phone Number',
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
                                    completePhoneNumber = phone.completeNumber;
                                  },
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            buildTextField(
                              label: 'Area',
                              hint: 'Enter your area',
                              controller: areaController,
                              prefixIcon: const Icon(
                                Icons.location_on_outlined,
                              ),
                            ),

                            const SizedBox(height: 30),

                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: isLoading
                                    ? null
                                    : () {
                                        submitWorker(context);
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: isLoading
                                    ? const CircularProgressIndicator(
                                        color: Colors.white,
                                      )
                                    : const Text(
                                        'Submit',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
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
