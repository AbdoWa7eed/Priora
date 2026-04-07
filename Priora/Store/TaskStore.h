//
//  TaskStore.h
//  Priora
//
//  Created by Abdelrahman on 07/04/2026.
//

#import <Foundation/Foundation.h>
#import "Task.h"

NS_ASSUME_NONNULL_BEGIN

@interface TaskStore : NSObject

+ (instancetype)initStore;

@property (nonatomic, readonly, copy) NSArray<Task *> *allTasks;

- (BOOL)addTask:(Task *)task;
- (BOOL)updateTask:(Task *)task;
- (BOOL)removeTask:(Task *)task;

@end

NS_ASSUME_NONNULL_END
