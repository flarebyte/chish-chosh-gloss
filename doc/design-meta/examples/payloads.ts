export type AdviceResult = {
  preferred: string;
  alternatives: string[];
  notes: string[];
};

// gh gloss advise "fetch user" --context ts --surface function --json
export const fetchUserAdvice: AdviceResult = {
  preferred: "fetchUser",
  alternatives: ["getUser"],
  notes: [
    "'fetch' is preferred when retrieval may trigger IO or remote access.",
    "'get' is reserved for local or already-available data.",
  ],
};

// gh gloss advise "get current user" --context ts --surface function --json
export const currentUserAdvice: AdviceResult = {
  preferred: "getCurrentUser",
  alternatives: [],
  notes: ["Use get for an already-available user."],
};

export type BatchAdviceInput = string[];
export type BatchAdviceResult = AdviceResult[];

// gh gloss advise-batch --context ts --surface function --json
export const batchInput: BatchAdviceInput = ["get user", "fetch user", "user name"];
export const batchAdvice: BatchAdviceResult = [
  { preferred: "getUser", alternatives: [], notes: [] },
  fetchUserAdvice,
  { preferred: "userName", alternatives: [], notes: [] },
];

export const emptyBatchInput: BatchAdviceInput = [];
export const emptyBatchResult: BatchAdviceResult = [];

// Proposed follow-up: gh gloss search "receive current user" --semantic --json
export type SemanticSearchSketch = {
  input: string;
  matches: { expression_id: string; similarity: number }[];
};

export const semanticSearch: SemanticSearchSketch = {
  input: "receive current user",
  matches: [
    { expression_id: "get_current_user", similarity: 0.92 },
    { expression_id: "fetch_current_user", similarity: 0.81 },
  ],
};
