const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

exports.deleteUser = functions.https.onCall(async (data, context) => {
    const uid = data.uid;

    try {
        // Hapus dari Firebase Authentication
        await admin.auth().deleteUser(uid);

        // Hapus dari Firestore
        await admin.firestore().collection("users").doc(uid).delete();

        return { success: true, message: "User deleted successfully" };
    } catch (error) {
        return { success: false, error: error.message };
    }
});
