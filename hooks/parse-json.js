// stdin에서 JSON 읽어서 지정 필드 추출 (Windows 호환)
// 사용: echo '{"key":"val"}' | node ~/.claude/hooks/parse-json.js key
const chunks = [];
process.stdin.on('data', (chunk) => chunks.push(chunk));
process.stdin.on('end', () => {
  try {
    const input = JSON.parse(Buffer.concat(chunks).toString());
    const path = process.argv[2];
    const val = path.split('.').reduce((o, k) => o?.[k], input);
    process.stdout.write(val ?? '');
  } catch {
    process.exit(0);
  }
});
