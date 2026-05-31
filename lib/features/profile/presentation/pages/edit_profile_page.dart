import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instagram_app/features/profile/domain/entities/profile_user.dart';
import 'package:instagram_app/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:instagram_app/features/profile/presentation/cubits/profile_states.dart';
import 'package:instagram_app/shared/components/constrained_scaffold.dart';
import 'package:instagram_app/shared/components/my_text_field.dart';


class EditProfilePage extends StatefulWidget {
  final ProfileUser user;
  const EditProfilePage({super.key, required this.user});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final bioController = TextEditingController();
  PlatformFile? imagePickedFile;
  Uint8List? webImageBytes;

  @override
  void initState() {
    super.initState();
    bioController.text = widget.user.bio;
  }

  // Pick Image platform utility
  Future<void> pickImage() async {
    final result = await FilePicker.pickFiles(//////////////////////////////*************** */
      type: FileType.image,
      allowMultiple: false,
    );

    if (result != null) {
      setState(() {
        imagePickedFile = result.files.first;
        if (kIsWeb) {
          webImageBytes = imagePickedFile!.bytes;
        }
      });
    }
  }

  // Save changes callback logic
  void saveProfile() {
    final profileCubit = context.read<ProfileCubit>();

    if (bioController.text.isNotEmpty || imagePickedFile != null) {
      profileCubit.updateProfile(
        uid: widget.user.uid,
        newBio: bioController.text.trim(),
        mobileImagePath: kIsWeb ? null : imagePickedFile?.path,
        webImageBytes: kIsWeb ? webImageBytes : null,
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileLoaded) {
          Navigator.pop(context);
        }
      },
      builder: (context, state) {
        return ConstrainedScaffold(
          appBar: AppBar(
            title: const Text("Edit Profile"),
            centerTitle: true,
            actions: [
              IconButton(
                onPressed: saveProfile,
                icon: const Icon(Icons.check),////******************* */
              ),
            ],
          ),
          body: state is ProfileLoading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 25),
                      // Image Display configuration (Web / Mobile / Network fallback)
                      GestureDetector(
                        onTap: pickImage,
                        child: Center(
                          child: Container(
                            height: 120,
                            width: 120,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.secondary,
                              shape: BoxShape.circle,
                            ),
                            clipBehavior: Clip.hardEdge,
                            child: webImageBytes != null
                                ? Image.memory(webImageBytes!, fit: BoxFit.cover)
                                : (imagePickedFile != null && !kIsWeb)
                                    ? Image.file(File(imagePickedFile!.path!), fit: BoxFit.cover)
                                    : CachedNetworkImage(
                                        imageUrl: widget.user.profileImageUrl,
                                        placeholder: (context, url) => const CircularProgressIndicator(),
                                        errorWidget: (context, url, error) => const Icon(Icons.person, size: 60),
                                        fit: BoxFit.cover,
                                      ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 25),
                      // Edit Bio Input Field
                      MyTextField(
                        controller: bioController,
                        hintText: "Enter your bio...",
                        obscureText: false,
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}