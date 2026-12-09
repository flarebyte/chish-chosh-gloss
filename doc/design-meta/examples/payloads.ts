// Wire sketches from the existing examples. Command association and fields are open.
export type AdviceSketch = {
  preferred: string;
  alternatives: string[];
  notes: string[];
};

export const advice: AdviceSketch = {
  preferred: "fetchUser",
  alternatives: ["getUser"],
  notes: [
    "'fetch' is preferred when retrieval may trigger IO or remote access.",
    "'get' is reserved for local or already-available data.",
  ],
};

export type RankedMatchSketch = {
  input: string;
  match: string;
  confidence: number;
  alternatives: string[];
};

export const rankedMatch: RankedMatchSketch = {
  input: "receive current user",
  match: "get_current_user",
  confidence: 0.92,
  alternatives: ["fetch_current_user"],
};

export type BatchAdviceInputSketch = string[];
export const batchInput: BatchAdviceInputSketch = ["get user", "fetch user", "user name"];


export const currentUserAdvice: AdviceSketch = {
  preferred: "getCurrentUser",
  alternatives: ["fetchCurrentUser"],
  notes: ["Use get for an already-available user."],
};

export type BatchAdviceOutputSketch = AdviceSketch[];
export const batchAdvice: BatchAdviceOutputSketch = [
  { preferred: "getUser", alternatives: [], notes: [] },
  { preferred: "fetchUser", alternatives: [], notes: [] },
  { preferred: "userName", alternatives: [], notes: [] },
];
