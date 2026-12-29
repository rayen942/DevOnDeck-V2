export function createInitialContactDeveloperDialogState() {
  return {
    content: '',
    loading: false,
    error: '',
    success: '',
  };
}

export function contactDeveloperDialogReducer(state, action) {
  switch (action.type) {
    case 'candidateChanged':
      return createInitialContactDeveloperDialogState();
    case 'contentChanged':
      return { ...state, content: action.content, error: '' };
    case 'sending':
      return { ...state, loading: true, error: '', success: '' };
    case 'sent':
      return {
        ...state,
        content: '',
        loading: false,
        error: '',
        success: 'Votre message a bien été envoyé au candidat.',
      };
    case 'failed':
      return { ...state, loading: false, error: action.error };
    default:
      return state;
  }
}

export function createContactMessagePayload(recipientDeveloperId, content) {
  return {
    recipientDeveloperId,
    content: content.trim(),
  };
}
