/** Cloud errors never imply that the browser's local question library is gone. */
export function legacyCloudError(error: unknown): string {
  const message = typeof error === 'object' && error !== null && 'message' in error
    ? String(error.message) : String(error);
  if (/failed to fetch|fetch failed|network|load failed|abort|timeout/i.test(message)) {
    return 'Yerel bulut sunucusuna ulaşılamadı (127.0.0.1:54321). Bu, içerik atölyesinin giriş ekranı değildir. Hazırlanan sorular için “İçerik atölyesine dön” düğmesini kullan; giriş yapman gerekmez.';
  }
  if (/invalid login credentials/i.test(message)) return 'Bulut hesabının e-posta veya şifresi geçersiz. İçerik atölyesi için hesap gerekmez.';
  return 'Bulut işlemi tamamlanamadı. Yerel içeriklerini incelemek için içerik atölyesine dönebilirsin.';
}
