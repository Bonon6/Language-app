const functions = require('firebase-functions');
const admin = require('firebase-admin');
const OpenAI = require('openai');

admin.initializeApp();

// Initialize OpenAI with API key from Firebase Functions config
const openai = new OpenAI({
  apiKey: functions.config().openai?.key || process.env.OPENAI_API_KEY,
});

/**
 * Generate a lesson using GPT-5
 * Callable function: generateLesson
 */
exports.generateLesson = functions.https.onCall(async (data, context) => {
  // Ensure user is authenticated
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'User must be authenticated to generate lessons.'
    );
  }

  const { ageTier = '7-9', topic, langMode = 'en_base' } = data;

  if (!topic) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      'topic is required.'
    );
  }

  try {
    const ageText = ageTier === '7-9' ? 'young children (7-9 years)' :
                    ageTier === '10-12' ? 'pre-teens (10-12 years)' : 'children';
    const langText = langMode === 'en_base' ? 'English with Vietnamese translations' :
                     langMode === 'vi_base' ? 'Vietnamese with English translations' : 'bilingual';

    const completion = await openai.chat.completions.create({
      model: 'gpt-4',
      messages: [
        {
          role: 'system',
          content: `You are an expert language learning content creator for ${ageText}. Create engaging ${langText} lessons that are age-appropriate and educational.`,
        },
        {
          role: 'user',
          content: `Create a lesson about "${topic}" for ${ageText} in ${langText} format.

          Include:
          - Title in English and Vietnamese
          - Content/Story in both languages (4-6 short segments)
          - Each segment should be a single sentence in both languages
          - 3-5 vocabulary words with bilingual definitions
          - 2-3 practice prompts for speaking

          Format as JSON:
          {
            "title": "English Title",
            "titleVn": "Vietnamese Title",
            "content": "Full story in English",
            "contentVn": "Full story in Vietnamese",
            "segments": [
              {"textEn": "...", "textVn": "...", "startTime": 0, "endTime": 5000}
            ],
            "vocab": [
              {"word": "hello", "wordVn": "xin chào", "definition": "A greeting", "definitionVn": "Lời chào"}
            ],
            "prompts": ["Say hello in Vietnamese", "Introduce yourself"]
          }`,
        },
      ],
      temperature: 0.8,
      max_tokens: 2000,
    });

    const lessonData = JSON.parse(completion.choices[0].message.content);

    // Save to Firestore
    const lessonRef = await admin.firestore().collection('lessons').add({
      ...lessonData,
      ageTier,
      topic,
      langMode,
      type: 'focus',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      createdBy: context.auth.uid,
    });

    return {
      success: true,
      lessonId: lessonRef.id,
      lesson: lessonData,
    };
  } catch (error) {
    console.error('Error generating lesson:', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});

/**
 * Chat with AI for interactive learning
 * Callable function: chatReply
 */
exports.chatReply = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'Authentication required');
  }

  const { message, context: chatContext, history = [] } = data;

  if (!message) {
    throw new functions.https.HttpsError('invalid-argument', 'message is required');
  }

  try {
    const messages = [
      {
        role: 'system',
        content: `You are a friendly AI language tutor for children learning English and Vietnamese. Be encouraging, patient, and helpful. Keep responses short and simple. Use both English and Vietnamese when appropriate. Context: ${chatContext}`,
      },
      ...history.map(msg => ({
        role: msg.role,
        content: msg.content,
      })),
      {
        role: 'user',
        content: message,
      },
    ];

    const completion = await openai.chat.completions.create({
      model: 'gpt-4',
      messages,
      temperature: 0.7,
      max_tokens: 300,
    });

    return {
      success: true,
      reply: completion.choices[0].message.content,
    };
  } catch (error) {
    console.error('Error in chat reply:', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});

/**
 * Transcribe audio using Whisper
 * Callable function: transcribeAudio
 */
exports.transcribeAudio = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'Authentication required');
  }

  const { audioPath } = data;

  if (!audioPath) {
    throw new functions.https.HttpsError('invalid-argument', 'audioPath is required');
  }

  try {
    // For now, return a placeholder transcript
    // TODO: Integrate with Whisper API when ready
    const placeholderTranscripts = [
      'xin chào',
      'Hello, how are you?',
      'Tôi tên là Mai',
      'My name is John',
      'Chúc bạn một ngày tốt lành',
    ];

    const transcript = placeholderTranscripts[Math.floor(Math.random() * placeholderTranscripts.length)];

    return {
      success: true,
      transcript,
    };

    /* // Real Whisper implementation (uncomment when OpenAI key is available)
    const bucket = admin.storage().bucket();
    const file = bucket.file(audioPath);
    const [buffer] = await file.download();

    const transcription = await openai.audio.transcriptions.create({
      file: buffer,
      model: 'whisper-1',
    });

    return {
      success: true,
      transcript: transcription.text,
    };
    */
  } catch (error) {
    console.error('Error transcribing audio:', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});

/**
 * Grade pronunciation by comparing transcription with expected text
 * Callable function: gradePronunciation
 */
exports.gradePronunciation = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'Authentication required');
  }

  const { transcript, target, lessonId, attemptId } = data;

  if (!transcript || !target) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      'transcript and target are required'
    );
  }

  try {
    // Use GPT to grade the pronunciation
    const completion = await openai.chat.completions.create({
      model: 'gpt-4',
      messages: [
        {
          role: 'system',
          content: `You are an expert language pronunciation grader for children. Be encouraging and positive. Grade pronunciation attempts on accuracy, clarity, and effort.`,
        },
        {
          role: 'user',
          content: `Grade this pronunciation attempt:

Expected: "${target}"
Student said: "${transcript}"

Provide:
1. Score (0-100)
2. Positive feedback (short, encouraging)
3. One tip for improvement

Format as JSON:
{
  "pronunciation": 85,
  "feedback": "Great job! Your pronunciation was clear.",
  "tip": "Try to emphasize the first syllable more."
}`,
        },
      ],
      temperature: 0.7,
      max_tokens: 300,
    });

    const gradingResult = JSON.parse(completion.choices[0].message.content);

    // Update the attempt in Firestore
    const attemptData = {
      userId: context.auth.uid,
      lessonId: lessonId || null,
      phase: 'synthesis',
      transcript,
      target,
      pronunciation: gradingResult.pronunciation,
      feedback: gradingResult.feedback,
      tip: gradingResult.tip,
      completedAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    if (attemptId) {
      await admin.firestore().collection('lessonAttempts').doc(attemptId).update(attemptData);
    } else {
      await admin.firestore().collection('lessonAttempts').add({
        ...attemptData,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }

    return {
      success: true,
      pronunciation: gradingResult.pronunciation,
      feedback: gradingResult.feedback,
      tip: gradingResult.tip,
    };
  } catch (error) {
    console.error('Error grading pronunciation:', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});

/**
 * Synthesize text to speech using OpenAI TTS
 * Callable function: ttsSynthesize
 */
exports.ttsSynthesize = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'Authentication required');
  }

  const { text, language, voice } = data;

  if (!text || !language) {
    throw new functions.https.HttpsError('invalid-argument', 'text and language are required');
  }

  try {
    const mp3 = await openai.audio.speech.create({
      model: 'tts-1',
      voice: voice || 'alloy',
      input: text,
    });

    const buffer = Buffer.from(await mp3.arrayBuffer());

    // Upload to Firebase Storage
    const bucket = admin.storage().bucket();
    const fileName = `tts/${context.auth.uid}/${Date.now()}.mp3`;
    const file = bucket.file(fileName);

    await file.save(buffer, {
      metadata: {
        contentType: 'audio/mpeg',
      },
    });

    // Make the file publicly accessible
    await file.makePublic();

    const publicUrl = `https://storage.googleapis.com/${bucket.name}/${fileName}`;

    return {
      success: true,
      audioUrl: publicUrl,
    };
  } catch (error) {
    console.error('Error synthesizing speech:', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});

/**
 * Cloud function to handle new user creation
 * Trigger: onCreate for Firebase Auth
 */
exports.createUserProfile = functions.auth.user().onCreate(async (user) => {
  try {
    await admin.firestore().collection('users').doc(user.uid).set({
      id: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoURL,
      role: 'student',
      totalLessons: 0,
      totalMinutes: 0,
      streakDays: 0,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      lastActiveAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    console.log('User profile created for:', user.uid);
  } catch (error) {
    console.error('Error creating user profile:', error);
  }
});
