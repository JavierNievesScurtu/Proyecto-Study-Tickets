import {onCall, HttpsError} from "firebase-functions/v2/https";
import * as admin from "firebase-admin";

admin.initializeApp();

/**
 * Función para obtener un cromo aleatorio.
 * Se encarga de:
 * 1) Verificar que hay ticket dorado.
 * 2) Restar el ticket.
 * 3) Elegir el cromo y guardarlo en la colección del usuario.
 */
export const rollSticker = onCall(async (request) => {
  // Verificamos que el Usuario está autenticado
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "El usuario debe logearse");
  }

  const uid = request.auth.uid;
  const userRef = admin.firestore().collection("users").doc(uid);

  try {
    return await admin.firestore().runTransaction(async (transaction) => {
      const userDoc = await transaction.get(userRef);

      // Comprobamos que el usuario existe y tiene tickets
      if (!userDoc.exists || (userDoc.data()?.goldenTickets ?? 0) <= 0) {
        throw new HttpsError("failed-precondition", "No tiene tickets dorados disponibles");
      }

      // Generamos ID aleatorio del 1 al 24 que será el cromo que le ha tocado al usuario
      const stickerId = Math.floor(Math.random() * 24) + 1;

      // Obtenemos los datos del cromo del catálogo
      const stickerRef = admin.firestore().collection("stickers").doc(stickerId.toString());
      const stickerDoc = await transaction.get(stickerRef);

      // si no existe el cromo lanzamos error
      if (!stickerDoc.exists) {
        throw new HttpsError("not-found", "Cromo no encontrado en el catálogo");
      }

      const stickerData = stickerDoc.data();

      // Actualizamos los datos del usuario en Firestore
      transaction.update(userRef, {
        goldenTickets: admin.firestore.FieldValue.increment(-1), // restamos 1 ticket dorado
        stickersCollection: admin.firestore.FieldValue.arrayUnion(stickerId), // guardamos el cromo en la lista de cromos del usuario
      });

      // Devolvemos el objeto a la apliación
      return {
        id: stickerId,
        name: stickerData?.name,
        rarity: stickerData?.rarity,
        imageUrl: stickerData?.image_url,
        history: stickerData?.history,
      };
    });
  }catch (error) {
       console.error("Error en rollSticker:", error);

       if (error instanceof HttpsError) {
         throw error;
       }

       // Si es un error inesperado de código lanzamos error interno
       throw new HttpsError("internal", "Error interno en el servidor.");
     }
});