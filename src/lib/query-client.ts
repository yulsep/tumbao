import { QueryClient } from '@tanstack/react-query';

const ONE_MINUTE = 60 * 1000;

export const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      // The agenda changes a few times a day, so cached data stays fresh for a while.
      staleTime: 5 * ONE_MINUTE,
      retry: 1,
    },
  },
});
