import { Redirect } from 'expo-router';

// TODO: Check authentication state and redirect accordingly
// For now, always redirect to welcome screen
export default function Index() {
  const isAuthenticated = false;

  if (isAuthenticated) {
    return <Redirect href="/(tabs)/log" />;
  }

  return <Redirect href="/welcome" />;
}
