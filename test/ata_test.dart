import 'package:flutter_test/flutter_test.dart';
import 'package:ibirapay_pdv/solana.dart';

void main() {
  test('associated token accounts match real mainnet ones (created by Cipher sends, 10-25)', () {
    final usdc = solTokens['USDC']!.mint, usdt = solTokens['USDT']!.mint;
    expect(
      ataAddress('HTWZGfk86cgs3z8Qgpbpgkk3Pwjt98PCqpbknQ5wjqiQ', usdc),
      '5fuvs2XFHeYL6grSTJCXt2gh8TqUVAUzc5GQZqqDMzgH',
    );
    expect(
      ataAddress('FsZoDkjHZytZ6zn2uZDYVSAV676wtnd6Y8HuBUpJfHEq', usdc),
      'BEtUAJs2MchqwQgJ2SNMdjUGb9v8zJBBWQj5MaBAjNoa',
    );
    expect(
      ataAddress('FsZoDkjHZytZ6zn2uZDYVSAV676wtnd6Y8HuBUpJfHEq', usdt),
      '4L9p3qioa9f7xcenX76wKb7oJ9M1Y7VKtAW5Jb8jn2MM',
    );
  });
}
