; test-crypto-md5.lsp - crypto:md5 函数测试
(load "src/fun/test-framework")
(load "src/crypto/md5")

(test:suite 'crypto-md5)

(test:add-case 'crypto-md5 'test-md5-empty
  '((lambda () (crypto:md5 "")))
  "d41d8cd98f00b204e9800998ecf8427e")

(test:add-case 'crypto-md5 'test-md5-hello
  '((lambda () (crypto:md5 "hello")))
  "5d41402abc4b2a76b9719d911017c592")

(test:run-all)