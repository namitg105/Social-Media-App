import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instagram_app/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:instagram_app/features/post/domain/entities/post.dart';
import 'package:instagram_app/features/post/presentation/cubits/post_cubit.dart';
import 'package:instagram_app/features/post/presentation/cubits/post_states.dart';
import 'package:instagram_app/shared/components/constrained_scaffold.dart';
import 'package:instagram_app/shared/components/my_button.dart';
import 'package:instagram_app/shared/components/my_text_field.dart';

class UploadPostPage extends StatefulWidget {
  const UploadPostPage({super.key});

  @override
  State<UploadPostPage> createState() => _UploadPostPageState();
}

class _UploadPostPageState extends State<UploadPostPage> {
  final captionController = TextEditingController();
  PlatformFile? imagePickedFile;
  Uint8List? webImageBytes;

  // Choose file logic
  Future<void> pickImage() async {
    final result = await FilePicker.pickFiles(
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

  // Handle post generation 
  void uploadPost() {
    final authCubit = context.read<AuthCubit>();
    final postCubit = context.read<PostCubit>();

    if (captionController.text.isNotEmpty && imagePickedFile != null) {
      final user = authCubit.currentUser!;
      
      final newPost = Post(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: user.uid,
        userName: user.name,
        text: captionController.text.trim(),
        imageUrl: '',
        timestamp: DateTime.now(),
        likes: [],
        comments: [],
      );

      postCubit.createPost(
        newPost,
        mobileImagePath: kIsWeb ? null : imagePickedFile?.path,
        webImageBytes: kIsWeb ? webImageBytes : null,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Both an image selection and caption are strictly necessary.")),
      );
    }
  }

  @override
  void dispose() {
    captionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PostCubit, PostState>(
      listener: (context, state) {
        if (state is PostsLoaded) {
          Navigator.pop(context);
        }
      },
      builder: (context, state) {
        return ConstrainedScaffold(
          appBar: AppBar(
            title: const Text("Create Post"),
            centerTitle: true,
            actions: [
              IconButton(onPressed: uploadPost, icon: const Icon(Icons.done_rounded)),
            ],
          ),
          body: state is PostsLoading || state is PostsUploading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 25),
                        // Conditional target platform visual preview container
                        if (imagePickedFile != null)
                          Container(
                            height: 300,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            clipBehavior: Clip.hardEdge,
                            child: kIsWeb
                                ? Image.memory(webImageBytes!, fit: BoxFit.cover)
                                : Image.file(File(imagePickedFile!.path!), fit: BoxFit.cover),
                          ),
                        const SizedBox(height: 25),
                        MyButton(onTap: pickImage, text: "Pick Image"),
                        const SizedBox(height: 25),
                        MyTextField(
                          controller: captionController,
                          hintText: "Enter post caption...",
                          obscureText: false,
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}