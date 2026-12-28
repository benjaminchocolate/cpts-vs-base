#include <cstdio>

namespace
{
int failures = 0;

// assert() is disabled in Release builds.
#define check(condition)                                                 \
  do                                                                     \
  {                                                                      \
    if (!(condition))                                                    \
    {                                                                    \
      std::printf("FAILED %s:%d: %s\n", __FILE__, __LINE__, #condition); \
      ++failures;                                                        \
    }                                                                    \
  } while (false)
}  // namespace

int main()
{
  check(1 + 1 == 2);

  if (failures == 0) std::printf("All tests passed\n");
  return failures == 0 ? 0 : 1;
}
