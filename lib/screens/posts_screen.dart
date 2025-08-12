import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:social_app/globals.dart';
import 'package:social_app/services/auth_service.dart';
import 'package:social_app/services/firestore_service.dart';

class PostsScreen extends StatefulWidget {
  const PostsScreen({super.key});

  @override
  State<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends State<PostsScreen> {
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();
  int commentIndex = 0;


  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts'),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.blue),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    FirebaseAuth.instance.currentUser?.displayName ?? 'No Name',
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  Text(
                    FirebaseAuth.instance.currentUser?.email ?? 'No Email',
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                await AuthService().userLogout(context: context);
              },
            ),
          ],
        ),
      ),
      body: SizedBox(
        width: double.infinity,
        child: FirebaseAuth.instance.currentUser!.emailVerified == true
            ? verifiedUserView(context)
            : notVerifiedUserView(context),
      ),
    );
  }

  Column notVerifiedUserView(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Your email ${FirebaseAuth.instance.currentUser!.email} is not verified, please check your email for verification.',
        ),

        ElevatedButton(
          onPressed: () async {
            await FirebaseAuth.instance.currentUser!.sendEmailVerification();
          },
          child: const Text('Resend verification email'),
        ),
        ElevatedButton(
          onPressed: () async {
            await AuthService().userLogout(context: context);
          },
          child: const Text('Logout'),
        ),
        ElevatedButton(
          onPressed: () async {
            await FirebaseAuth.instance.currentUser!.reload();
            setState(() {});
          },
          child: const Text('refresh status'),
        ),
      ],
    );
  }

  Column verifiedUserView(BuildContext context) {
    // Dummy static posts data

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              CircleAvatar(
                child: Text(
                  FirebaseAuth.instance.currentUser?.displayName != null
                      ? FirebaseAuth.instance.currentUser!.displayName![0]
                        .toUpperCase()
                      : 'U',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _contentController,
                  decoration: InputDecoration(
                    hintText: "What's on your mind?",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey[200],
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
            IconButton(
              icon: const Icon(Icons.send, color: Colors.blue),
              onPressed: () async {
                if (FirebaseAuth.instance.currentUser == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('You must be logged in to post'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                if (!FirebaseAuth.instance.currentUser!.emailVerified) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please verify your email to post'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                if (_contentController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter some content'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                try {
                  await FirestoreService().addPost(
                    content: _contentController.text,
                    authorName: FirebaseAuth.instance.currentUser!.displayName ?? 'Anonymous',
                    uid: FirebaseAuth.instance.currentUser!.uid,
                  );
                  _contentController.clear();
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Post added successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to add post: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
        Expanded(
          child: StreamBuilder(
            stream: FirestoreService().getPostsStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (snapshot.hasData && snapshot.data!.docs.isEmpty) {
                return const Center(child: Text('No posts available'));
              } else if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                var posts = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    if (post.data() != null && post.data() is Map<String, dynamic>) {
                      return _postView(post, context);
                    }
                    return const SizedBox.shrink();
                  },
                );
              } else {
                return SizedBox();
              }
            },
          ),
        ),
      ],
    );
  }
  Widget _postView(QueryDocumentSnapshot post, BuildContext context) {
  final data = post.data() as Map<String, dynamic>?;
  
  if (data == null) {
    return const SizedBox.shrink();
  }

  final authorName = data['authorName']?.toString() ?? 'Unknown';
  final content = data['content']?.toString() ?? '';
  final uid = data['uid']?.toString() ?? '';
  final likes = (data['likes'] as List?) ?? [];
  
  List<dynamic> currentLikes = List.from(likes);
  
  bool alreadyLiked = currentLikes.any(
    (like) =>  
      like['uid'] == FirebaseAuth.instance.currentUser!.uid,
  );

  var userLike = currentLikes.firstWhere(
    (like) => 
      like['uid'] == FirebaseAuth.instance.currentUser!.uid,
    orElse: () => null,
  );

  return Card(
    elevation: 4,
    margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                child: Text(
                  authorName.isNotEmpty 
                    ? authorName[0].toUpperCase() 
                    : 'U'
                )
              ),
              const SizedBox(width: 10),
              Text(
                authorName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Spacer(),
              // التحقق من وجود uid قبل المقارنة
              if (uid.isNotEmpty && 
                  FirebaseAuth.instance.currentUser?.uid != null &&
                  FirebaseAuth.instance.currentUser!.uid == uid) ...[
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete Post'),
                        content: const Text(
                          'Are you sure you want to delete this post?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              FirestoreService().deletePost(postId: post.id);
                              Navigator.of(context).pop();
                            },
                            child: const Text(
                              'Delete',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              IconButton(
                icon: alreadyLiked && userLike != null
                    ? Text(
                        getLikeType((userLike as Map)['type']?.toString() ?? 'like'),
                        style: const TextStyle(fontSize: 26),
                      )
                    : const Icon(
                        Icons.thumb_up_alt_outlined,
                        color: Colors.grey,
                      ),
                onLongPress: () {
                  showDialog(
                    context: context,
                    builder: (context) => Dialog(
                      child: SizedBox(
                        height: 50,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: likeTypes.map((type) {
                            return GestureDetector(
                              onTap: () {
                                List<dynamic> updatedLikes = List.from(currentLikes);
                                
                                if (alreadyLiked && userLike != null) {
                                  // تحديث النوع إذا كان المستخدم قد أعجب مسبقاً
                                  updatedLikes.removeWhere(
                                    (like) => 
                                      like['uid'] == FirebaseAuth.instance.currentUser!.uid,
                                  );
                                  
                                  updatedLikes.add({
                                    'uid': FirebaseAuth.instance.currentUser!.uid,
                                    'type': type,
                                  });
                                } else {
                                  // إضافة إعجاب جديد
                                  updatedLikes.add({
                                    'uid': FirebaseAuth.instance.currentUser!.uid,
                                    'type': type,
                                  });
                                }

                                FirestoreService().updateLikes(
                                  newLikesList: updatedLikes,
                                  postId: post.id,
                                );

                                Navigator.pop(context);
                              },
                              child: Text(
                                getLikeType(type),
                                style: const TextStyle(fontSize: 30),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  );
                },
                onPressed: () {
                  List<dynamic> updatedLikes = List.from(currentLikes);
                  
                  if (alreadyLiked) {
                    // إزالة الإعجاب
                    updatedLikes.removeWhere(
                      (like) => 
                        like['uid'] == FirebaseAuth.instance.currentUser!.uid,
                    );
                  } else {
                    // إضافة إعجاب جديد
                    updatedLikes.add({
                      'uid': FirebaseAuth.instance.currentUser!.uid,
                      'type': 'like',
                    });
                  }

                  FirestoreService().updateLikes(
                    newLikesList: updatedLikes,
                    postId: post.id,
                  );
                },
              ),
              Text(
                currentLikes.length.toString(),
              ),
              Spacer(),
              IconButton(
                icon: const Icon(Icons.comment, color: Colors.grey),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: TextField(
                        controller: _commentController,
                        decoration: const InputDecoration(
                          hintText: 'Enter your comment',
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Close'),
                        ),
                        Spacer(),
                        TextButton(
                          onPressed: () {
                            FirestoreService().addComment(
                              postId: post.id,
                              content: _commentController.text,
                              authorName: FirebaseAuth.instance.currentUser!.displayName!,
                              uid: FirebaseAuth.instance.currentUser!.uid,
                            );
                            _commentController.clear();
                            Navigator.of(context).pop();
                          },
                          child: const Text('Submit'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
}