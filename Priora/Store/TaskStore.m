//
//  TaskStore.m
//  Priora
//
//  Created by Abdelrahman on 07/04/2026.
//
#import "TaskStore.h"

@interface TaskStore ()
@property (nonatomic, strong) NSMutableArray<Task *> *privateTasks;
@end

@implementation TaskStore

static NSString * const PrioraTasksKey = @"PrioraSavedTasks";

+ (instancetype)initStore {
    static TaskStore *sharedStore = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedStore = [[self alloc] initPrivate];
    });
    return sharedStore;
}

- (instancetype)initPrivate {
    self = [super init];
    if (self) {
        _privateTasks = [NSMutableArray array];
        [self loadTasks];
    }
    return self;
}

- (instancetype)init {
    @throw [NSException exceptionWithName:@"Singleton"
                                   reason:@"Use +[TaskStore initStore]"
                                 userInfo:nil];
}


- (NSArray<Task *> *)allTasks {
    return [self.privateTasks copy];
}

- (BOOL)addTask:(Task *)task {
    

    if (!task) return NO;
    
    
    [self.privateTasks insertObject:task atIndex:0];
    
    BOOL success = [self saveChanges];
    
    if (!success) {
        [self.privateTasks removeObjectAtIndex:0];
    }
    return success;
}

- (BOOL)updateTask:(Task *)task {
    NSUInteger index = [self.privateTasks indexOfObject:task];
    
    if (index != NSNotFound) {
        Task *oldTask = self.privateTasks[index];
        [self.privateTasks replaceObjectAtIndex:index withObject:task];
        
        BOOL success = [self saveChanges];
        if (!success) {
            [self.privateTasks replaceObjectAtIndex:index withObject:oldTask];
        }
        return success;
    }
    return NO;
}

- (BOOL)removeTask:(Task *)task {
    NSUInteger index = [self.privateTasks indexOfObject:task];
    if (index != NSNotFound) {
        Task *removedTask = self.privateTasks[index];
        [self.privateTasks removeObjectAtIndex:index];
        
        BOOL success = [self saveChanges];
        if (!success) {
            [self.privateTasks insertObject:removedTask atIndex:index];
        }
        return success;
    }
    return NO;
}

- (BOOL)saveChanges {
    NSError *error = nil;
    
    NSArray *tasksToSave = [self.privateTasks copy];
    
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:tasksToSave
                                         requiringSecureCoding:YES
                                                         error:&error];

    if (data && !error) {
        [[NSUserDefaults standardUserDefaults] setObject:data forKey:PrioraTasksKey];
        return [[NSUserDefaults standardUserDefaults] synchronize];
    }
    
    NSLog(@"Save failed: %@", error.localizedDescription);
    return NO;
}

- (void)loadTasks {
    NSData *data = [[NSUserDefaults standardUserDefaults] objectForKey:PrioraTasksKey];
    
    if (data) {
        NSError *error = nil;
        NSSet *classes = [NSSet setWithArray:@[[NSArray class], [Task class], [NSString class], [NSDate class]]];
        
        NSArray *decodedArray = [NSKeyedUnarchiver unarchivedObjectOfClasses:classes
                                                                    fromData:data
                                                                       error:&error];
        
        if (decodedArray) {
            _privateTasks = [decodedArray mutableCopy];
        } else {
            _privateTasks = [NSMutableArray array];
        }
    } else {
        NSLog(@"No data found in NSUserDefaults for key: %@", PrioraTasksKey);
        _privateTasks = [NSMutableArray array];
    }
}

@end
