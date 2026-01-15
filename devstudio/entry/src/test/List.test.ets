import dontaineirongTest from './dontaineirong.test'
import localUnitTest from './LocalUnit.test';

export default function testsuite() {
  localUnitTest();
  dontaineirongTest()
}