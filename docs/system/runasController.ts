import { Request, Response } from "express";
import { db } from "../config/firebase";
import { assertPremium, canPreview, markPreviewConsumed } from "./entitlementsController";

const normalizeKeyword = (value: string) =>
  value
    .toLowerCase()
    .normalize("NFD")
    .replace(/\p{Diacritic}/gu, "")
    .replace(/[^a-z0-9]+/g, " ")
    .trim();

const extractKeywords = (value: string) => {
  const normalized = normalizeKeyword(value);
  return Array.from(new Set(normalized.split(" ").filter((token) => token.length > 2)));
};

const selectSequence = async (categoryId?: string, keyword?: string) => {
  let query: FirebaseFirestore.Query = db.collection("runas_sequences");
  if (categoryId) {
    query = query.where("categoryId", "==", categoryId).limit(50);
  }
  const snapshot = await query.limit(50).get();
  if (snapshot.empty) return null;
  let items = snapshot.docs.map((doc) => ({ id: doc.id, ...doc.data() } as any));

  if (keyword) {
    const normalized = normalizeKeyword(keyword);
    const filtered = items.filter((item) => {
      const text = `${item.heading || ""} ${item.line || ""}`.toLowerCase();
      return text.includes(normalized) || (item.runes || "").toLowerCase().includes(normalized);
    });
    if (filtered.length > 0) {
      items = filtered;
    }
  }

  return items[Math.floor(Math.random() * items.length)];
};

const buildProtocolText = (sequence: any) =>
  `Runa sugerida: ${sequence.runes || sequence.raw}. Visualiza o traza el símbolo y repite su nombre con respiración consciente para potenciar ${sequence.categoryId || "tu intención"}.`;

export const previewRunas = async (req: Request, res: Response) => {
  try {
    const uid = req.user.uid;
    const { category, keyword, title } = req.body;

    const allowed = await canPreview(uid, "runas");
    if (!allowed) {
      res.status(403).json({ error: "Preview consumed", message: "Preview already used" });
      return;
    }

    const sequence = await selectSequence(category as string, keyword as string);
    if (!sequence) {
      res.status(404).json({ error: "Not found", message: "No sequence found" });
      return;
    }

    const protocolText = buildProtocolText(sequence);
    await markPreviewConsumed(uid, "runas");

    res.json({
      preview: true,
      title: title || sequence.heading || `Runa para ${keyword || category || "equilibrio"}`,
      categoryId: category || sequence.categoryId || "general",
      result: {
        runa: sequence.runes,
        description: sequence.line || sequence.heading || "",
        protocolText,
        runaUrl: sequence.runaUrl || "",
      },
    });
  } catch (error: any) {
    console.error("Preview runas error:", error);
    res.status(500).json({ error: "Server error", message: error.message });
  }
};

export const generateRunas = async (req: Request, res: Response) => {
  try {
    const uid = req.user.uid;
    const { category, keyword, title } = req.body;

    const isPremium = await assertPremium(uid);
    if (!isPremium) {
      res.status(403).json({ error: "Premium required", message: "Upgrade required" });
      return;
    }

    const sequence = await selectSequence(category as string, keyword as string);
    if (!sequence) {
      res.status(404).json({ error: "Not found", message: "No sequence found" });
      return;
    }

    const protocolText = buildProtocolText(sequence);
    const doc = {
      title: title || sequence.heading || `Runa para ${keyword || category || "equilibrio"}`,
      categoryId: category || sequence.categoryId || "general",
      input: { keyword: keyword || "", category: category || "" },
      result: {
        runa: sequence.runes,
        description: sequence.line || sequence.heading || "",
        protocolText,
        runaUrl: sequence.runaUrl || "",
      },
      createdAt: new Date(),
    };

    const ref = await db.collection("users").doc(uid).collection("runas_history").add(doc);
    res.status(201).json({ id: ref.id, ...doc });
  } catch (error: any) {
    console.error("Generate runas error:", error);
    res.status(500).json({ error: "Server error", message: error.message });
  }
};

export const listRunasHistory = async (req: Request, res: Response) => {
  try {
    const uid = req.user.uid;
    const { from, to, category } = req.query;

    let query: FirebaseFirestore.Query = db.collection("users").doc(uid).collection("runas_history");

    if (category) {
      query = query.where("categoryId", "==", category);
    }

    if (from) {
      const fromDate = new Date(String(from));
      query = query.where("createdAt", ">=", fromDate);
    }

    if (to) {
      const toDate = new Date(String(to));
      query = query.where("createdAt", "<=", toDate);
    }

    const snapshot = await query.orderBy("createdAt", "desc").get();
    const items = snapshot.docs.map((doc) => ({ id: doc.id, ...doc.data() }));

    res.json(items);
  } catch (error: any) {
    console.error("List runas history error:", error);
    res.status(500).json({ error: "Server error", message: error.message });
  }
};

export const getRunasHistory = async (req: Request, res: Response) => {
  try {
    const uid = req.user.uid;
    const { id } = req.params;
    const doc = await db.collection("users").doc(uid).collection("runas_history").doc(id).get();

    if (!doc.exists) {
      res.status(404).json({ error: "Not found", message: "History not found" });
      return;
    }

    res.json({ id: doc.id, ...doc.data() });
  } catch (error: any) {
    console.error("Get runas history error:", error);
    res.status(500).json({ error: "Server error", message: error.message });
  }
};

export const deleteRunasHistory = async (req: Request, res: Response) => {
  try {
    const uid = req.user.uid;
    const { id } = req.params;
    await db.collection("users").doc(uid).collection("runas_history").doc(id).delete();
    res.json({ message: "Deleted" });
  } catch (error: any) {
    console.error("Delete runas history error:", error);
    res.status(500).json({ error: "Server error", message: error.message });
  }
};

export const searchRunasSequences = async (req: Request, res: Response) => {
  try {
    const { query, category, limit } = req.query;

    if (!query) {
      res.status(400).json({ error: "Missing fields", message: "query is required" });
      return;
    }

    const tokens = extractKeywords(String(query));
    if (tokens.length === 0) {
      res.status(400).json({ error: "Invalid query", message: "query must include at least one keyword" });
      return;
    }

    let firestoreQuery: FirebaseFirestore.Query = db.collection("runas_sequences");

    if (category) {
      firestoreQuery = firestoreQuery.where("categoryId", "==", category);
    }

    firestoreQuery = firestoreQuery.where("keywords", "array-contains", tokens[0]);

    const max = Math.min(Number(limit) || 20, 50);
    const snapshot = await firestoreQuery.limit(max).get();
    const items = snapshot.docs.map((doc) => ({ id: doc.id, ...doc.data() }));

    res.json(items);
  } catch (error: any) {
    console.error("Search runas sequences error:", error);
    res.status(500).json({ error: "Server error", message: error.message });
  }
};

export const listRunasProtocols = async (req: Request, res: Response) => {
  try {
    const { category } = req.query;
    let query: FirebaseFirestore.Query = db.collection("protocolos").where("tipo", "==", "runas");

    if (category) {
      query = query.where("categoria", "==", category);
    }

    const snapshot = await query.get();
    const items = snapshot.docs.map((doc) => ({ id: doc.id, ...doc.data() }));
    res.json(items);
  } catch (error: any) {
    console.error("List runas protocols error:", error);
    res.status(500).json({ error: "Server error", message: error.message });
  }
};

export const getRunasProtocol = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;
    const doc = await db.collection("protocolos").doc(id).get();

    if (!doc.exists) {
      res.status(404).json({ error: "Not found", message: "Protocol not found" });
      return;
    }

    const data = doc.data() as any;
    if (data.tipo !== "runas") {
      res.status(400).json({ error: "Invalid type", message: "Protocol is not runas" });
      return;
    }

    res.json({ id: doc.id, ...data });
  } catch (error: any) {
    console.error("Get runas protocol error:", error);
    res.status(500).json({ error: "Server error", message: error.message });
  }
};
