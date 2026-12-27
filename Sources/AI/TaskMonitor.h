#import "Shared.h"
typedef struct {
    int nodes, approve, deny, waiting, running, finished, read;
    int bubbles, suggestions, answerNodes, cancel, accept;
    BOOL web, doubao, list, dialog, interrupted;
    double deadline;
} Hints;
@interface TaskMonitor : NSObject {
    BOOL dbReady, dbHadEnd, dbArmed;
    int dbCount, dbLength, dbPendingSamples;
    double dbLast;
    NSDictionary *old[2];
    id windows[3];
    int pid[3], prior[3], quiet[3];
    BOOL waiting[3], done[3];
    double began[3];
}
- (NSArray *)scan:(NSArray *)enabled;
- (void)clear:(int)index;

- (void)compare:(NSDictionary *)rows index:(int)i;
- (void)observe:(Hints)h index:(int)i;
- (int)statusAtIndex:(int)i;
@end
